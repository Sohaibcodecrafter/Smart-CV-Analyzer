# Setup Guide

## Requirements

- Flutter stable SDK
- Dart SDK included with Flutter
- Firebase CLI
- FlutterFire CLI
- Android command-line tools or Android Studio for Android builds
- Xcode for iOS builds on macOS

## Install Dependencies

```bash
flutter pub get
```

## Environment Setup

Copy `.env.example` to `.env` and fill in values for your own project. The app does not read `.env` automatically; use the file as a local checklist and pass values with `--dart-define`.

## Firebase

```bash
dart pub global activate flutterfire_cli
firebase login
flutterfire configure
```

Select Android, iOS, Web, and desktop platforms as needed. Generated files are local and ignored by Git.

## Run Locally

```bash
flutter run \
  --dart-define=GEMINI_API_KEY=your_key \
  --dart-define=CLOUDINARY_CLOUD_NAME=your_cloud \
  --dart-define=CLOUDINARY_UPLOAD_PRESET=your_preset \
  --dart-define=FIREBASE_API_KEY=your_firebase_key \
  --dart-define=FIREBASE_APP_ID=your_app_id \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=your_sender_id \
  --dart-define=FIREBASE_PROJECT_ID=your_project_id \
  --dart-define=FIREBASE_AUTH_DOMAIN=your_project.firebaseapp.com \
  --dart-define=FIREBASE_STORAGE_BUCKET=your_bucket
```

## Quality Checks

```bash
flutter analyze
flutter test
```

## Troubleshooting

- Missing Firebase files: run `flutterfire configure`.
- Gemini returns empty output: check key permissions, billing, and model availability.
- Cloudinary upload fails: confirm the preset is unsigned and allows raw files.
- Android build fails with NDK errors: install the NDK version requested by Gradle or Flutter.
- Web CORS issues: verify Cloudinary upload preset and Firebase authorized domains.
