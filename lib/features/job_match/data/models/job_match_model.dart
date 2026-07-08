import 'package:cloud_firestore/cloud_firestore.dart';

class JobMatchAnalysis {
  final String recommendedRole;
  final int compatibilityScore;
  final String applicationRecommendation;
  final List<String> matchingSkills;
  final List<String> missingSkills;
  final List<String> strengths;
  final List<String> improvements;
  final String summary;
  final String coverLetter;
  final String jobDescription;
  final String? jobTitle;
  final String? company;
  final DateTime? date;

  JobMatchAnalysis({
    required this.recommendedRole,
    required this.compatibilityScore,
    required this.applicationRecommendation,
    required this.matchingSkills,
    required this.missingSkills,
    required this.strengths,
    required this.improvements,
    required this.summary,
    required this.coverLetter,
    required this.jobDescription,
    this.jobTitle,
    this.company,
    this.date,
  });

  factory JobMatchAnalysis.fromJson(Map<String, dynamic> json) {
    return JobMatchAnalysis(
      recommendedRole: json['recommended_role'] ?? '',
      compatibilityScore: json['compatibility_score'] ?? 0,
      applicationRecommendation: json['application_recommendation'] ?? '',
      matchingSkills: List<String>.from(json['matching_skills'] ?? []),
      missingSkills: List<String>.from(json['missing_skills'] ?? []),
      strengths: List<String>.from(json['strengths'] ?? []),
      improvements: List<String>.from(json['improvements'] ?? []),
      summary: json['summary'] ?? '',
      coverLetter: json['cover_letter'] ?? '',
      jobDescription: json['job_description'] ?? '',
      jobTitle: json['job_title'],
      company: json['company'],
      date: json['date'] != null ? (json['date'] as Timestamp).toDate() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'recommended_role': recommendedRole,
      'compatibility_score': compatibilityScore,
      'application_recommendation': applicationRecommendation,
      'matching_skills': matchingSkills,
      'missing_skills': missingSkills,
      'strengths': strengths,
      'improvements': improvements,
      'summary': summary,
      'cover_letter': coverLetter,
      'job_description': jobDescription,
      'job_title': jobTitle,
      'company': company,
      'date': date != null ? Timestamp.fromDate(date!) : Timestamp.now(),
    };
  }

  String get compatibilityColor {
    if (compatibilityScore >= 80) return '#10B981'; // Green
    if (compatibilityScore >= 60) return '#F59E0B'; // Yellow
    if (compatibilityScore >= 40) return '#EF4444'; // Red
    return '#6B7280'; // Gray
  }

  String get recommendationIcon {
    switch (applicationRecommendation) {
      case 'Strongly Recommended':
        return '🎯';
      case 'Recommended':
        return '✅';
      case 'Consider Applying':
        return '🤔';
      case 'Not Recommended':
        return '❌';
      default:
        return '📊';
    }
  }
}
