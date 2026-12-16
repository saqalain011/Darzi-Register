# darzi_register

A Flutter app for tailors: customers, measurements, orders and payments.
SQLite on the phone is the single source of truth, so the app works offline.
Google is used only for sign-in and for a private Drive backup.

## Google sign-in and Drive backup

The code is complete; these console steps must be done once for the project
number in `android/app/google-services.json` (project `darzi-register-1bf79`,
package `com.saqib.darzi_register`):

1. **Firebase Authentication**: enable the **Google** sign-in provider.
2. **Android app registration**: add package `com.saqib.darzi_register` with the
   debug **and** release SHA-1 fingerprints, then download `google-services.json`
   into `android/app/`.
3. **Google Cloud console**: enable the **Google Drive API**, configure the
   OAuth consent screen, and keep the **web** OAuth client (client type 3) in
   `google-services.json`. Add test users while the app is unverified.
   Only `https://www.googleapis.com/auth/drive.appdata` is requested.

The backup lives in the user's hidden Drive app data folder and contains the
database, order photos and the local shop profile. Customers, measurements,
orders and payments never leave the phone except through that backup.

If any of these steps is missing, the app shows a message instead of crashing.
iOS is not configured for Firebase in this project yet.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
