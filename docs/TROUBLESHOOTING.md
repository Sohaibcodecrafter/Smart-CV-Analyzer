# Troubleshooting and FAQ

## Firebase initialization fails

Run `flutterfire configure`, confirm your Firebase project exists, and pass the required `FIREBASE_*` dart defines.

## Android build cannot find google-services.json

Generate it with FlutterFire or download it from Firebase Console. Keep it local because it is ignored by Git.

## Gemini analysis returns null

Check that `GEMINI_API_KEY` is set, the model is available for your account, and the uploaded file is readable.

## Cloudinary upload fails

Confirm `CLOUDINARY_CLOUD_NAME` and `CLOUDINARY_UPLOAD_PRESET` are set. The upload preset must be unsigned and allow raw documents.

## How do I deploy Flutter Web?

```bash
flutter build web --release
```

Host the `build/web` output on Firebase Hosting, Netlify, Vercel, or another static host. Add your web domain to Firebase authorized domains.

## How do I build Android?

```bash
flutter build apk --release
```

For Play Store releases, configure a release signing key and build an app bundle with `flutter build appbundle`.

## How do I build iOS?

Use macOS with Xcode installed:

```bash
flutter build ios --release
```

Configure signing in Xcode before distribution.
