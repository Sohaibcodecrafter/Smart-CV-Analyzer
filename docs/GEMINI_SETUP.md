# Gemini Setup

## Create API Key

1. Open Google AI Studio.
2. Create a Gemini API key.
3. Restrict and rotate the key as needed.

## Configure App

```bash
--dart-define=GEMINI_API_KEY=your_key
```

## Model Usage

The app sends resume bytes and structured prompts to Gemini and expects JSON responses. The services parse the JSON into Dart models for display and storage.

## Production Notes

Client-side API keys can be extracted from released apps. For production:

- Move Gemini calls to a backend.
- Authenticate app users before analysis.
- Rate-limit requests.
- Validate uploaded file type and size.
- Avoid storing sensitive resume contents unless users consent.
