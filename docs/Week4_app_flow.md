# Week 4 - app flow

1. App starts -> AuthGate checks Firebase Auth.
2. Not signed in -> Login screen. Signed in -> reads users/{uid}.greenhouseId -> opens the app.
3. Home listens to greenhouses/{id}/state/current and shows the update time.
4. Control writes devices/{id}.isOn and shows a confirmation within 5 seconds.
5. Sign out returns to Login.
