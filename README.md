# SmartCV Analyzer

[![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=111)](https://firebase.google.com)
[![Gemini AI](https://img.shields.io/badge/Gemini_AI-4285F4?logo=google&logoColor=white)](https://ai.google.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

AI-powered ATS resume analyzer built with Flutter, Firebase, Gemini AI, and Cloudinary.

SmartCV Analyzer helps candidates understand how applicant tracking systems may read their resume, identify missing keywords, extract skills, track analysis history, and compare a resume against job descriptions.

## Features

- ATS score analysis
- Resume parsing for PDF, DOC, and DOCX uploads
- Keyword detection
- Skill extraction
- ATS improvement suggestions
- Job match analysis against a job description
- Cover letter generation
- Resume history tracking
- Firebase Authentication
- Google Sign-In
- Cloud Storage integration
- Dark mode
- Cross-platform support for Android, iOS, Web, Windows, macOS, and Linux

## Screenshots

| Intro | Sign In | Sign Up |
| --- | --- | --- |
| ![Intro](assets/screenshots/intro.jpeg) | ![Sign In](assets/screenshots/sign%20in.jpeg) | ![Sign Up](assets/screenshots/sign%20up.jpeg) |

| Home | Upload | ATS Analysis |
| --- | --- | --- |
| ![Home](assets/screenshots/Home.jpeg) | ![Upload](assets/screenshots/upload.jpeg) | ![Analysis](assets/screenshots/analysis.jpeg) |

| Suggestions | Job Match | Results |
| --- | --- | --- |
| ![Suggestions](assets/screenshots/suggestions.jpeg) | ![Job Match](assets/screenshots/job%20match.jpeg) | ![Results](assets/screenshots/results.jpeg) |

| Cover Letter | History | Profile |
| --- | --- | --- |
| ![Cover Letter](assets/screenshots/cover%20leter.jpeg) | ![History](assets/screenshots/history.jpeg) | ![Profile](assets/screenshots/profile.jpeg) |

## Architecture

SmartCV Analyzer is a Flutter application that uses Provider for state management, Firebase for authentication and persistence, Cloudinary for resume file uploads, and Gemini AI for resume and job-match analysis.

```mermaid
flowchart TD
    User["User"]
    Flutter["Flutter App"]
    Cloudinary["Cloudinary Upload"]
    Gemini["Gemini Analysis"]
    Firestore["Firestore Storage"]
    Dashboard["Dashboard & History"]

    User --> Flutter
    Flutter --> Cloudinary
    Flutter --> Gemini
    Gemini --> Firestore
    Firestore --> Dashboard
```

## Folder Structure

```text
.
├── android/                 # Android platform project
├── ios/                     # iOS platform project
├── lib/
│   ├── core/
│   │   ├── config/          # Environment-backed app configuration
│   │   ├── constants/       # Shared constants
│   │   ├── services/        # Auth, Firebase, Firestore, storage, upload services
│   │   └── theme/           # Light/dark theme support
│   ├── features/
│   │   ├── analysis/        # Resume analysis models, services, pages
│   │   ├── auth/            # Login, registration, auth widgets
│   │   ├── dashboard/       # Home, history, settings dashboard tabs
│   │   ├── job_match/       # Job match analysis and cover letter flow
│   │   ├── legal/           # Privacy policy page
│   │   ├── profile/         # Profile update UI
│   │   └── splash/          # Splash screen
│   ├── firebase_options.dart
│   └── main.dart
├── docs/                    # Architecture, setup, integration guides
├── test/                    # Flutter tests
├── web/                     # Web platform files
└── windows/ macos/ linux/   # Desktop platform projects
```

## Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/Sohaibcodecrafter/Smart-CV-Analyzer.git
   cd Smart-CV-Analyzer
   ```

2. Install dependencies:

   ```bash
   flutter pub get
   ```

3. Copy the environment template:

   ```bash
   cp .env.example .env
   ```

4. Configure Firebase:

   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

   This generates local Firebase platform files such as `android/app/google-services.json`. These files are intentionally ignored by Git.

5. Configure Cloudinary:

   - Create a Cloudinary account.
   - Create an unsigned upload preset for resume uploads.
   - Add the cloud name and preset to your local run command.

6. Configure Gemini:

   - Create an API key in Google AI Studio.
   - Restrict the key in Google Cloud before production use.

7. Run the app:

   ```bash
   flutter run \
     --dart-define=GEMINI_API_KEY=your_gemini_key \
     --dart-define=CLOUDINARY_CLOUD_NAME=your_cloud_name \
     --dart-define=CLOUDINARY_UPLOAD_PRESET=your_unsigned_preset \
     --dart-define=FIREBASE_API_KEY=your_firebase_api_key \
     --dart-define=FIREBASE_APP_ID=your_firebase_app_id \
     --dart-define=FIREBASE_MESSAGING_SENDER_ID=your_sender_id \
     --dart-define=FIREBASE_PROJECT_ID=your_project_id \
     --dart-define=FIREBASE_AUTH_DOMAIN=your_project.firebaseapp.com \
     --dart-define=FIREBASE_STORAGE_BUCKET=your_project.appspot.com
   ```

See [docs/SETUP.md](docs/SETUP.md) for a complete onboarding guide.

## Environment Variables

| Variable | Required | Description |
| --- | --- | --- |
| `GEMINI_API_KEY` | Yes | Google Gemini API key for AI analysis |
| `CLOUDINARY_CLOUD_NAME` | Yes | Cloudinary cloud name |
| `CLOUDINARY_UPLOAD_PRESET` | Yes | Unsigned Cloudinary upload preset |
| `FIREBASE_PROJECT_ID` | Yes | Firebase project ID |
| `FIREBASE_API_KEY` | Yes | Firebase web/mobile API key |
| `FIREBASE_APP_ID` | Yes | Firebase application ID |
| `FIREBASE_MESSAGING_SENDER_ID` | Yes | Firebase sender ID |
| `FIREBASE_AUTH_DOMAIN` | Web/desktop | Firebase Auth domain |
| `FIREBASE_STORAGE_BUCKET` | Yes | Firebase Storage bucket |
| `FIREBASE_MEASUREMENT_ID` | Optional | Analytics measurement ID |
| `FIREBASE_IOS_BUNDLE_ID` | iOS/macOS | Apple bundle ID |

## Security

- No production credentials are stored in the repository.
- Firebase platform files are ignored and should be generated locally.
- Gemini, Firebase, and Cloudinary values are supplied through `--dart-define`.
- Firebase Authentication protects user accounts.
- Firestore and Storage rules should restrict access to each user's own data.
- For production, proxy Gemini calls through a trusted backend to avoid exposing AI provider keys in client builds.

Read [SECURITY.md](SECURITY.md) before deploying a public instance.

## Roadmap

- Resume PDF export
- Multiple ATS profiles
- Job matching improvements
- AI resume generator
- Cover letter generator enhancements
- Admin analytics dashboard
- Backend proxy for AI and upload workflows
- App store release automation

## Contributing

Contributions are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md), open an issue for larger changes, and keep pull requests focused.

Good first areas include documentation, tests, Firebase setup examples, accessibility improvements, and UI polish.

## License

SmartCV Analyzer is released under the [MIT License](LICENSE).
