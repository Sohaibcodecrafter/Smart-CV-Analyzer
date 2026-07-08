# Firebase Setup

## Create Project

1. Open the Firebase Console.
2. Create a project.
3. Enable Authentication.
4. Enable Firestore.
5. Enable Storage if using profile images or file persistence.

## Authentication

Enable:

- Email/password
- Google Sign-In

For Google Sign-In on Android, add SHA-1 and SHA-256 fingerprints in Firebase project settings.

## FlutterFire

```bash
dart pub global activate flutterfire_cli
firebase login
flutterfire configure
```

Generated platform files must remain local:

- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`
- `macos/Runner/GoogleService-Info.plist`

## Rules

Start with strict authenticated-user rules. Example intent:

- Users can read/write only their own analysis history.
- Users can upload only their own files.
- Public unauthenticated access is denied.

Review rules before production.
