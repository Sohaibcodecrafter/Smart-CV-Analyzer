# API Integration

## Gemini

Gemini powers resume analysis, job matching, and cover letter generation through the `google_generative_ai` package.

Configuration:

```bash
--dart-define=GEMINI_API_KEY=your_key
```

Production guidance:

- Restrict the key.
- Monitor quota and spend.
- Prefer a backend proxy for public production apps.
- Validate and sanitize model responses before saving them.

## Cloudinary

Cloudinary stores uploaded resume files using an unsigned upload preset.

Configuration:

```bash
--dart-define=CLOUDINARY_CLOUD_NAME=your_cloud
--dart-define=CLOUDINARY_UPLOAD_PRESET=your_preset
```

Production guidance:

- Limit allowed formats to PDF, DOC, and DOCX.
- Set upload size limits.
- Use signed uploads from a backend for sensitive production workflows.

## Firebase

Firebase provides authentication, Firestore, and optional Storage integration.

Configuration:

```bash
--dart-define=FIREBASE_API_KEY=your_key
--dart-define=FIREBASE_APP_ID=your_app_id
--dart-define=FIREBASE_MESSAGING_SENDER_ID=your_sender_id
--dart-define=FIREBASE_PROJECT_ID=your_project_id
--dart-define=FIREBASE_AUTH_DOMAIN=your_project.firebaseapp.com
--dart-define=FIREBASE_STORAGE_BUCKET=your_bucket
```

Production guidance:

- Enable Firebase App Check.
- Lock Firestore and Storage rules to authenticated user IDs.
- Restrict API keys by domain, package name, and SHA certificate where applicable.
