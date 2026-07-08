# Contributing

Thank you for helping improve SmartCV Analyzer.

## Development Workflow

1. Fork the repository.
2. Create a focused branch:

   ```bash
   git checkout -b feat/short-description
   ```

3. Install dependencies:

   ```bash
   flutter pub get
   ```

4. Make your changes with tests or docs where appropriate.
5. Run checks:

   ```bash
   flutter analyze
   flutter test
   ```

6. Open a pull request using the PR template.

## Commit Style

Use Conventional Commits:

- `feat: add resume export`
- `fix: handle empty Gemini response`
- `docs: expand Firebase setup`
- `chore: update CI`
- `security: remove committed credential`

## Pull Request Guidelines

- Keep each PR focused on one problem.
- Explain user impact and testing performed.
- Add screenshots for UI changes.
- Avoid committing generated files, secrets, APKs, or local platform config.

## Local Configuration

Use `.env.example` as a checklist. The app reads runtime values through `--dart-define`, not from committed secrets.
