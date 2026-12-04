# AquaLeaf

**AquaLeaf** helps home greenhouse-and-pool owners automate climate, watering and pool safety, and shows how much water and energy the automation saves - all in one mobile app (Flutter + Firebase).

## The problem

Our target user is a family or hobby grower with a small greenhouse that has a pool built into it. Today they:
- check pool pH and chlorine manually - easy to forget or get wrong
- deal with pool evaporation raising greenhouse humidity, which can damage plants
- find out about leaks, pump failures or temperature drops too late, after damage is done
- have no idea how much water and electricity the greenhouse costs until the bill arrives

## Our extra feature and track

AquaLeaf monitors and auto-corrects pool water quality and humidity balance, on top of the standard greenhouse automation - the pool is part of the greenhouse, not a separate system.

**Direction (track): Resource savings.** The **Resources** tab shows water and energy used, what was spent since the 1st of the month (updated with every hourly reading), an estimate for the month in tenge with editable tariffs, and the savings compared with manual mode. An AI assistant that suggests when to water and how to save is planned (shown as "soon").

## Core features (required)

| # | Module | Where in the app |
|---|--------|------------------|
| M1 | Authentication | Login screen, profile, "forgot password"; each user sees only their own greenhouse |
| M2 | Dashboard | Home: air temperature, humidity, soil moisture, light level |
| M3 | Remote control | Control: irrigation, ventilation, heating (+ pool heater), on/off |
| M4 | Operating modes | Manual/auto per device; e.g. "soil moisture < 30% -> water for 2 min" |
| M5 | Notifications | Alerts screen: in-app alert when a parameter leaves its allowed range |
| M6 | History and charts | History: Day / Week / Month charts (28 days of data) |
| M7 | Settings | Thresholds, watering schedule, tariffs, language |
| M8 | Failure handling | "No connection" state, no crash, recovers automatically |

## App navigation

Home - History - Control - Resources - Settings

Control has three zones switched by swipe: Greenhouse (Flowers), Pool, Greenhouse (Seedlings). The interface is available in Russian, English and Kazakh.

## Architecture

Three parts, as required by the brief:
- **Greenhouse simulator** - `tools/seed.js` fills Firestore with test data (28 days of history); `tools/simulate.js` writes a new reading every hour (`--demo`: every 10 seconds)
- **Server** - Firebase (Cloud Firestore + Authentication); the app reads data and sends commands only through it
- **Mobile app** - Flutter, one codebase for Android and iOS; screens in `lib/screens`, repositories in `lib/data`

Details and the Firestore data structure: [docs/Week_2.pdf](docs/Week_2.pdf)

## Run it

```bash
flutter pub get
flutter run -d chrome        # or an Android emulator / device
```

Not in the repository (secrets): `lib/firebase_options.dart`, `android/app/google-services.json`, `tools/serviceAccountKey.json`. Ask Zhansaya for the first two; the service key is only needed to run the scripts in `tools/`.

```bash
cd tools && npm install
node seed.js                 # test data
node simulate.js --demo      # live readings for the demo
```

## Team

| Member | Role |
|--------|------|
| Zhansaya (janeke91) | Backend / data layer (Firebase), security, integration |
| Saida | UI/UX design (Figma, style, logo) |
| Yeren | Mobile development (screens, navigation) |
| Aziza | Testing, documentation, presentation and demo |

## Documents

- Week 1 (project charter): [docs/Week_1.pdf](docs/Week_1.pdf)
- Week 2 (stack, architecture, data structure): [docs/Week_2.pdf](docs/Week_2.pdf)
- **Figma prototype:** https://www.figma.com/proto/DNUMj09d0i7j06rlAEUOLO/AquaLeaf?node-id=1-21&p=f&t=Zc3V8t6r509EwysB-1&scaling=min-zoom&content-scaling=fixed&page-id=0%3A1&starting-point-node-id=1%3A413

## Credits

Photos in the app are from Unsplash/Pexels (free licence).

## Status

Week 3: app skeleton with live Firebase data - tested on web; app works also on android, live data will be tested soon.
