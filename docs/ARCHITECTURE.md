# Architecture

SmartCV Analyzer is organized as a feature-first Flutter application with shared platform services under `lib/core`.

## Layers

- Presentation: Flutter pages and widgets under `features/*/presentation`.
- Data models: Typed Dart models under `features/*/data/models`.
- Services: Firebase, Cloudinary, Gemini, storage, and authentication services.
- Configuration: `lib/core/config/api_config.dart` and `lib/firebase_options.dart` read values from `--dart-define`.

## Runtime Flow

```mermaid
sequenceDiagram
    participant User
    participant App as Flutter App
    participant Cloudinary
    participant Gemini
    participant Firestore

    User->>App: Upload resume
    App->>Cloudinary: Upload PDF/DOC/DOCX
    Cloudinary-->>App: secure_url
    App->>Gemini: Send resume bytes and analysis prompt
    Gemini-->>App: JSON analysis
    App->>Firestore: Store analysis history
    App-->>User: Show score, skills, keywords, suggestions
```

## State Management

Provider is used for authentication and theme state. Feature pages call services directly today; future work can introduce repositories or use cases if the business logic grows.

## External Services

- Firebase Authentication: Email/password and Google Sign-In.
- Firestore: Resume analysis and job match history.
- Firebase Storage: Optional user file/profile storage.
- Cloudinary: Unsigned upload preset for resume file hosting.
- Gemini AI: Resume analysis, job match scoring, and cover letter generation.

## Security Boundaries

Client builds can expose compile-time values. For production, put Gemini calls behind a backend proxy and apply Firebase App Check, Storage rules, and Firestore rules.
