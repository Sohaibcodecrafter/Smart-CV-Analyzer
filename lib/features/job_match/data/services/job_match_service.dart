import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/job_match_model.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/services/cloudinary_service.dart';

class JobMatchService {
  /// Analyzes a CV against a job description and generates a comprehensive match report
  /// with cover letter. Works on both web and mobile.
  Future<JobMatchAnalysis?> analyzeJobMatch({
    required dynamic resumeFile,
    required String jobDescription,
    String? jobTitle,
    String? company,
    String? fileName,
  }) async {
    try {
      if (!ApiConfig.hasGeminiConfig) {
        throw StateError('Gemini is not configured.');
      }

      late Uint8List fileBytes;
      late String actualFileName;
      late String extension;

      // Handle both mobile (File) and web (Uint8List + fileName) cases
      if (kIsWeb && resumeFile is Uint8List && fileName != null) {
        // Web: Use provided bytes and filename
        fileBytes = resumeFile;
        actualFileName = fileName;
        extension = fileName.split('.').last.toLowerCase();
      } else if (resumeFile is File) {
        // Mobile: Use File object
        actualFileName = resumeFile.path.split(Platform.pathSeparator).last;
        extension = actualFileName.split('.').last.toLowerCase();
        fileBytes = await resumeFile.readAsBytes();
      } else {
        throw Exception('Invalid file data provided for job matching');
      }

      debugPrint('JobMatchService: Starting analysis for $actualFileName');

      // ── Step 1: Upload CV to Cloudinary (optional, for record keeping) ──
      debugPrint('JobMatchService: Uploading CV...');
      await CloudinaryService().uploadCV(resumeFile, fileName: actualFileName);

      // ── Step 2: Prepare MIME type ─────────────────────────────────────
      final mimeType = switch (extension) {
        'pdf' => 'application/pdf',
        'docx' =>
          'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'doc' => 'application/msword',
        _ => 'application/octet-stream',
      };

      // ── Step 3: Analyze with Gemini ATS Expert ────────────────────────
      debugPrint('JobMatchService: Sending to Gemini ATS analyzer...');
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: ApiConfig.geminiApiKey,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          temperature: 0.3, // Slightly higher for creative cover letter writing
        ),
      );

      final prompt =
          '''
You are an Expert ATS Analyzer, Recruiter, Career Coach, and Hiring Manager.
Your task is to analyze a candidate's CV/resume against a job description and provide a detailed but concise job match analysis.

Job Description:
$jobDescription

Instructions:
Analyze the candidate's resume against the provided job description.

Evaluate:
- Skills Match
- Experience Match  
- Education Match
- Project/Relevance Match
- Overall Candidate Suitability

Identify:
- Skills present in both the resume and job description
- Important missing skills
- Strengths of the candidate
- Areas for improvement
- Whether the candidate should apply for this role

Generate a professional cover letter tailored specifically to this job and candidate resume profile.
The cover letter should:
- Be professional and concise
- Be between 250-350 words
- Mention relevant skills and experience
- Explain why the candidate is a strong fit
- Avoid placeholders such as [Company Name] or [Your Name]
- Be ready to submit immediately
- Use actual company name if provided: ${company ?? 'the organization'}
- Reference specific job title if provided: ${jobTitle ?? 'this position'}

Response Format:
Return ONLY valid JSON.
{
  "recommended_role": "string",
  "compatibility_score": 0,
  "application_recommendation": "Strongly Recommended | Recommended | Consider Applying | Not Recommended",
  "matching_skills": [
    "skill1",
    "skill2"
  ],
  "missing_skills": [
    "skill1", 
    "skill2"
  ],
  "strengths": [
    "strength1",
    "strength2"
  ],
  "improvements": [
    "improvement1",
    "improvement2"
  ],
  "summary": "short professional assessment",
  "cover_letter": "complete cover letter text"
}

Rules:
- Compatibility score must be between 0 and 100.
- Be realistic and objective.
- Do not invent skills or experience.
- Only use information found in the resume and job description.
- Return valid JSON only.
- Do not include markdown, explanations, notes, or extra text outside the JSON response.
''';

      final response = await model.generateContent([
        Content.multi([DataPart(mimeType, fileBytes), TextPart(prompt)]),
      ]);

      final responseText = response.text ?? '';
      if (responseText.isEmpty) {
        throw Exception('Gemini returned an empty job match analysis.');
      }

      debugPrint('JobMatchService: Parsing response...');

      // ── Step 4: Parse the JSON response ───────────────────────────────
      final Map<String, dynamic> data = jsonDecode(responseText);

      return JobMatchAnalysis(
        recommendedRole: data['recommended_role']?.toString() ?? 'General Role',
        compatibilityScore: (data['compatibility_score'] as num?)?.toInt() ?? 0,
        applicationRecommendation:
            data['application_recommendation']?.toString() ??
            'Consider Applying',
        matchingSkills: List<String>.from(data['matching_skills'] ?? []),
        missingSkills: List<String>.from(data['missing_skills'] ?? []),
        strengths: List<String>.from(data['strengths'] ?? []),
        improvements: List<String>.from(data['improvements'] ?? []),
        summary: data['summary']?.toString() ?? '',
        coverLetter: data['cover_letter']?.toString() ?? '',
        jobDescription: jobDescription,
        jobTitle: jobTitle,
        company: company,
        date: DateTime.now(),
      );
    } catch (e) {
      debugPrint('Error during Job Match Analysis: $e');
      return null;
    }
  }
}
