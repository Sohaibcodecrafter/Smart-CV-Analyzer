# Cloudinary Setup

## Create Cloud

1. Create a Cloudinary account.
2. Copy your cloud name.
3. Open Settings > Upload.
4. Create an unsigned upload preset.
5. Allow raw files for PDF, DOC, and DOCX uploads.

## Configure App

```bash
--dart-define=CLOUDINARY_CLOUD_NAME=your_cloud_name
--dart-define=CLOUDINARY_UPLOAD_PRESET=your_unsigned_preset
```

## Security Notes

Unsigned upload presets are convenient for demos but should be constrained:

- Limit file size.
- Limit allowed formats.
- Use folder restrictions.
- Use signed uploads from a backend for production.
