// tools/seed.js — fills Firestore with AquaLeaf test data.
// Run from the tools folder:  node seed.js
// Needs tools/serviceAccountKey.json (never commit it) and your user's UID below.
const { initializeApp, cert } = require("firebase-admin/app");
const { getFirestore, Timestamp } = require("firebase-admin/firestore");
const key = require("./serviceAccountKey.json");

const OWNER_UID = process.env.OWNER_UID || "OWylToof0Oa0TjcjqtJ79eFoKkt1"; // Authentication -> Users -> User UID
const OWNER_EMAIL = process.env.OWNER_EMAIL || "aigerim@aqualeaf.test";
const GH = process.env.GH || "gh1"; // greenhouse id

initializeApp({ credential: cert(key) });
const db = getFirestore();
const ts = (d) => Timestamp.fromDate(d);

const now = new Date();
const minutesAgo = (m) => new Date(now.getTime() - m * 60000);
const round = (x, p = 1) => Math.round(x * 10 ** p) / 10 ** p;
// small deterministic "noise" so every run gives the same data
const noise = (i, k) => Math.sin(i * 12.9898 + k * 78.233) * 0.5;

// ---------- history: 7 days, one reading every 3 hours (56 documents) ----------
function buildHistory() {
  const rows = [];
  const steps = 7 * 8; // 56
  let soil = 46;
  let hourCursor = new Date(now.getTime() - steps * 3 * 3600 * 1000);
  for (let i = 0; i < steps; i++) {
    // simulate 3 hours of soil drying and the 07:00 / 19:00 watering
    for (let h = 0; h < 3; h++) {
      hourCursor = new Date(hourCursor.getTime() + 3600 * 1000);
      const hr = hourCursor.getHours();
      const daysAgo = Math.floor((now - hourCursor) / 86400000);
      const dryDay = daysAgo === 3 || daysAgo === 4; // two days without watering -> below 30%
      soil -= dryDay ? 0.65 : 0.55;
      if ((hr === 7 || hr === 19) && !dryDay) soil += 12;
      soil = Math.min(62, Math.max(15, soil));
    }
    const t = new Date(now.getTime() - (steps - 1 - i) * 3 * 3600 * 1000);
    const hour = t.getHours();
    const wave = Math.sin(((hour - 9) / 24) * 2 * Math.PI);
    let airTemp = 21 + 5 * wave + noise(i, 1);
    let airHumidity = 62 - 8 * wave + noise(i, 2) * 3;
    let poolPh = 7.4 + noise(i, 3) * 0.2;
    if (i === 30) airTemp = 45; // out-of-range: overheating
    if (i === 38) airHumidity = 82; // out-of-range: humidity
    if (i === 20) poolPh = 8.1; // out-of-range: pool pH
    rows.push({
      ts: ts(t),
      airTemp: round(airTemp),
      airHumidity: round(airHumidity),
      soilMoisture: round(soil),
      poolPh: round(poolPh, 2),
      waterUsedL: round(80 + 24 * Math.abs(noise(i, 4)) * 2 + ((hour >= 6 && hour <= 8) || (hour >= 18 && hour <= 20) ? 20 : 0)),
      energyKwh: round(1.3 + 0.7 * (hour < 7 || hour > 20 ? 1 : 0) + Math.abs(noise(i, 5)) * 0.6, 2),
    });
  }
  return rows;
}

async function main() {
  if (OWNER_UID.startsWith("PASTE")) throw new Error("Set OWNER_UID at the top of seed.js");
  const gh = db.collection("greenhouses").doc(GH);
  const batch = db.batch();

  // greenhouse + user
  batch.set(gh, { name: process.env.GH_NAME || "Aigerim's greenhouse", location: "Atyrau", ownerUid: OWNER_UID });
  batch.set(db.collection("users").doc(OWNER_UID), {
    displayName: process.env.OWNER_NAME || "Aigerim",
    email: OWNER_EMAIL,
    greenhouseId: GH,
    language: "ru",
    fcmToken: "",
  });

  // current readings (matches the Figma screens; 32 C is above the 30 C threshold)
  batch.set(gh.collection("state").doc("current"), {
    airTemp: 24,
    airHumidity: 68,
    soilMoisture: 42,
    lightLux: 540,
    poolPh: 7.4,
    poolChlorine: 1.2,
    poolWaterTemp: 27,
    ...(GH === 'gh1' ? {} : { airTemp: 19, airHumidity: 55, soilMoisture: 51, lightLux: 380 }),
    updatedAt: ts(now),
  });

  // devices: 3 required + pool heater
  const devices = {
    irrigation: { isOn: false, mode: "auto" },
    ventilation: { isOn: true, mode: "auto" },
    heating: { isOn: true, mode: "manual" },
    poolHeater: { isOn: true, mode: "auto" },
    seedIrrigation: { isOn: true, mode: "auto" },
    seedHeating: { isOn: true, mode: "manual" },
  };
  for (const [id, d] of Object.entries(devices)) {
    batch.set(gh.collection("devices").doc(id), { ...d, updatedBy: "user", updatedAt: ts(now) });
  }

  // settings
  batch.set(gh.collection("settings").doc("thresholds"), {
    airTempMin: 16,
    airTempMax: 30,
    soilMoistureMin: 30,
    airHumidityMax: 65,
    poolPhMin: 7.2,
    poolPhMax: 7.6,
    irrigationMinutes: 2,
    waterTariff: 90,
    energyTariff: 25,
    schedule: ["07:00", "19:00"],
  });

  // history (fixed ids, so re-running overwrites instead of duplicating)
  buildHistory().forEach((row, i) => {
    batch.set(gh.collection("history").doc("h" + String(i).padStart(3, "0")), row);
  });

  // alerts
  const alerts = [
    { id: "a1", type: "overheat", severity: "critical", message: "Перегрев в теплице: 32°C, выше порога 30°C", ts: ts(minutesAgo(10)), isRead: false, isActive: true },
    { id: "a2", type: "humidity_high", severity: "warning", message: "Влажность бассейна выше нормы: 68%", ts: ts(minutesAgo(25)), isRead: false, isActive: true },
    { id: "a3", type: "ph_out_of_range", severity: "info", message: "Датчик pH откалиброван", ts: ts(minutesAgo(60 * 20)), isRead: true, isActive: false },
  ];
  alerts.forEach(({ id, ...a }) => batch.set(gh.collection("alerts").doc(id), a));

  // events (device change log)
  const events = [
    { deviceId: "irrigation", action: "on", source: "auto", ts: ts(minutesAgo(60 * 5)) },
    { deviceId: "irrigation", action: "off", source: "auto", ts: ts(minutesAgo(60 * 5 - 2)) },
    { deviceId: "heating", action: "on", source: "user", ts: ts(minutesAgo(120)) },
    { deviceId: "ventilation", action: "on", source: "auto", ts: ts(minutesAgo(30)) },
  ];
  events.forEach((e, i) => batch.set(gh.collection("events").doc("e" + i), e));

  await batch.commit();
  console.log("Done: greenhouse, user, state, 4 devices, settings, 56 history rows, 3 alerts, 4 events.");
}

main().catch((e) => {
  console.error("ERROR:", e.message);
  process.exit(1);
});
