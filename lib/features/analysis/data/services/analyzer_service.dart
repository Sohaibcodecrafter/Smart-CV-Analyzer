import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/cv_analysis_model.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/services/cloudinary_service.dart';

class AnalyzerService {
  /// Uploads the CV to Cloudinary, then sends it to Gemini for deep analysis.
  /// Returns a [CVAnalysis] with real AI-generated scores and suggestions.
  ///
  /// Works on both mobile (using File) and web (using bytes + filename)
  Future<CVAnalysis?> analyzeResume(
    dynamic fileData, {
    String? fileName,
  }) async {
    try {
      if (!ApiConfig.hasGeminiConfig) {
        throw StateError('Gemini is not configured.');
      }

      late String actualFileName;
      late Uint8List fileBytes;
      late String extension;

      // Handle both mobile (File) and web (Uint8List + fileName) cases
      if (kIsWeb && fileData is Uint8List && fileName != null) {
        // Web: Use provided bytes and filename
        fileBytes = fileData;
        actualFileName = fileName;
        extension = fileName.split('.').last.toLowerCase();
      } else if (fileData is File) {
        // Mobile: Use File object
        actualFileName = fileData.path.split(Platform.pathSeparator).last;
        extension = actualFileName.split('.').last.toLowerCase();
        fileBytes = await fileData.readAsBytes();
      } else {
        throw Exception('Invalid file data provided');
      }

      // ── Step 1: Upload to Cloudinary ──────────────────────────
      debugPrint('Uploading CV to Cloudinary...');
      final cloudinaryUrl = await CloudinaryService().uploadCV(
        fileData,
        fileName: actualFileName,
      );

      // ── Step 2: Prepare MIME type ─────────────────────────────
      final mimeType = switch (extension) {
        'pdf' => 'application/pdf',
        'docx' =>
          'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'doc' => 'application/msword',
        _ => 'application/octet-stream',
      };

      // ── Step 3: Analyze with Gemini ────────────────────────────
      debugPrint('Sending CV to Gemini for analysis...');
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: ApiConfig.geminiApiKey,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          temperature: 0.2,
        ),
      );

      const prompt = '''
You are a professional CV/Resume expert and ATS (Applicant Tracking System) specialist.
Carefully analyze the provided CV document and return a JSON object with exactly this structure:

{
  "score": <integer 0-100 representing overall CV quality>,
  "status": <"Excellent" if score>=90 | "High" if score>=75 | "Good" if score>=60 | "Low" otherwise>,
  "skills": [<up to 8 specific skills detected in the CV>],
  "keywords": [<up to 6 important industry keywords or terms found in the CV>],
  "atsReadability": <"Optimal" if the CV is clean and ATS-friendly | "Low" if it has issues>,
  "skillsMatchPercent": <integer 0-100 representing how well skills cover the candidate's field>,
  "keyTermsPercent": <integer 0-100 representing keyword density and relevance>,
  "atsPercent": <integer 0-100 representing ATS compatibility score>,
  "suggestions": [
    {
      "type": <short category: "Skills" | "Format" | "Content" | "ATS" | "Achievements" | "Design">,
      "message": <one specific, actionable piece of advice>
    }
  ]
}

Evaluate on these criteria:
- Work experience quality and relevance (quantified achievements, action verbs)
- Skills section completeness and relevance
- Education and certifications
- ATS compatibility (no tables, graphics, unusual fonts, proper section headers)
- Overall formatting and readability
- Professional summary / objective strength
- Contact information completeness

Provide 4-6 suggestions. Return ONLY valid JSON, no markdown, no extra text.
''';

      final response = await model.generateContent([
        Content.multi([DataPart(mimeType, fileBytes), TextPart(prompt)]),
      ]);

      final responseText = response.text ?? '';
      if (responseText.isEmpty) {
        throw Exception('Gemini returned an empty response.');
      }

      // ── Step 4: Parse the JSON response ───────────────────────
      final Map<String, dynamic> data = jsonDecode(responseText);

      return CVAnalysis(
        score: (data['score'] as num?)?.toInt() ?? 70,
        status: data['status']?.toString() ?? 'Good',
        skills: List<String>.from(data['skills'] ?? []),
        keywords: List<String>.from(data['keywords'] ?? []),
        atsReadability: data['atsReadability']?.toString() ?? 'Not Checked',
        skillsMatchPercent: (data['skillsMatchPercent'] as num?)?.toInt() ?? 80,
        keyTermsPercent: (data['keyTermsPercent'] as num?)?.toInt() ?? 75,
        atsPercent: (data['atsPercent'] as num?)?.toInt() ?? 85,
        suggestions: List<Map<String, String>>.from(
          (data['suggestions'] ?? []).map(
            (s) => {
              'type': s['type']?.toString() ?? 'Suggestion',
              'message': s['message']?.toString() ?? '',
            },
          ),
        ),
        fileName: actualFileName,
        date: DateTime.now(),
        cloudinaryUrl: cloudinaryUrl,
      );
    } catch (e) {
      debugPrint('Error during Gemini Analysis: $e');
      return null;
    }
  }
}
