# Week 3 - test checklist (AquaLeaf)

Build tested: Android APK (`flutter build apk --release`) and web (`flutter run -d chrome`).

## Week 3 requirements

| # | Requirement | Result |
|---|-------------|--------|
| 1 | App runs on a phone or emulator | |
| 2 | All Figma screens open through navigation | |
| 3 | Database has 4+ current readings | |
| 4 | Database has 3+ devices with on/off state | |
| 5 | Database has settings and 7+ days of history | |
| 6 | Test data contains out-of-range values (45 C, humidity 82 %, pH 8.1) | |
| 7 | App shows data from the database | |
| 8 | Database code is in a separate data layer (`lib/data`) | |
| 9 | No keys or passwords on GitHub | |

## Manual test cases

| # | Steps | Expected | Pass |
|---|-------|----------|------|
| T1 | Open the app, log in | Home screen opens | |
| T2 | Open Home, History, Control, Resources, Settings | Every tab opens | |
| T3 | Control: swipe left/right | Zones switch (Flowers, Pool, Seedlings) | |
| T4 | In Firebase console change `state/current.airTemp` to 45 | New value is shown in the app | |
| T5 | Control: toggle a device | Switch changes and the value is saved in `devices` | |
| T6 | History: Day / Week / Month | Charts differ by period | |
| T7 | Resources: run `node simulate.js --demo` | "Spent since the 1st" grows | |
| T8 | Settings: change language to English and Kazakh | All screens change language | |
| T9 | Settings: change a tariff | Monthly bill on Resources is recalculated | |
| T10 | Turn on airplane mode | "No connection" state, no crash | |
| T11 | Turn the network back on | App recovers by itself | |
