# Security Policy

## Supported Versions

Security updates target the `main` branch until the project starts publishing versioned releases.

## Reporting a Vulnerability

Please do not open public issues for vulnerabilities. Email the maintainer or use GitHub private vulnerability reporting if enabled.

Include:

- Affected feature or platform
- Reproduction steps
- Impact
- Suggested fix, if known

## Credential Handling

This repository must not contain production secrets, API keys, service account files, private certificates, APK signing keys, or Firebase platform files.

The following files are intentionally ignored:

- `.env`
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`
- `macos/Runner/GoogleService-Info.plist`
- `*.keystore`, `*.jks`, `*.p12`, `*.pem`, `*.key`

## Production Recommendations

- Restrict Firebase API keys by platform and domain.
- Enforce Firestore and Storage rules per authenticated user.
- Use App Check for Firebase resources.
- Proxy Gemini requests through a backend service before public production use.
- Rotate any credential that was ever committed to source control.
