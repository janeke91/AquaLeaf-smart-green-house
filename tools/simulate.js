// tools/simulate.js — pretends to be the greenhouse sensors: writes one usage reading per hour.
// Run:  node simulate.js          (real mode: one reading every hour)
//       node simulate.js --demo   (demo mode: one reading every 10 seconds)
const { initializeApp, cert } = require("firebase-admin/app");
const { getFirestore, Timestamp } = require("firebase-admin/firestore");
const key = require("./serviceAccountKey.json");
initializeApp({ credential: cert(key) });
const db = getFirestore();
const col = db.collection("greenhouses").doc("gh1").collection("history");
const demo = process.argv.includes("--demo");
const r = (x, p = 1) => Math.round(x * 10 ** p) / 10 ** p;

async function tick() {
  const t = new Date();
  const h = t.getHours();
  const wave = Math.sin(((h - 9) / 24) * 2 * Math.PI);
  const watering = (h >= 6 && h <= 8) || (h >= 18 && h <= 20);
  const row = {
    ts: Timestamp.fromDate(t),
    airTemp: r(21 + 5 * wave + (Math.random() - 0.5)),
    airHumidity: r(62 - 8 * wave + (Math.random() - 0.5) * 3),
    soilMoisture: r(45 + (Math.random() - 0.5) * 6),
    poolPh: r(7.4 + (Math.random() - 0.5) * 0.2, 2),
    waterUsedL: r(30 + Math.random() * 10 + (watering ? 8 : 0)),
    energyKwh: r(0.45 + (h < 7 || h > 20 ? 0.25 : 0) + Math.random() * 0.2, 2),
  };
  await col.doc("live_" + t.getTime()).set(row);
  // live current readings: the Home screen updates by itself
  await col.parent.collection("state").doc("current").set({
    airTemp: row.airTemp,
    airHumidity: row.airHumidity,
    soilMoisture: row.soilMoisture,
    lightLux: Math.round(520 + 60 * Math.sin(t.getTime() / 60000) + Math.random() * 30),
    poolPh: row.poolPh,
    poolChlorine: r(1.2 + (Math.random() - 0.5) * 0.2, 2),
    poolWaterTemp: r(27 + (Math.random() - 0.5) * 0.6),
    updatedAt: Timestamp.fromDate(t),
  }, { merge: true });
  console.log(t.toLocaleTimeString(), "+", row.waterUsedL, "L", row.energyKwh, "kWh");
}
tick();
setInterval(tick, demo ? 10000 : 3600000);
