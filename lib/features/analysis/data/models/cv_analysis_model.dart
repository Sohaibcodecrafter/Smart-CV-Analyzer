class CVAnalysis {
  final int score;
  final String status; // Excellent, High, Good, Low
  final List<String> skills;
  final List<String> keywords;
  final String atsReadability;
  final List<Map<String, String>> suggestions;
  final String? fileName;
  final DateTime? date;
  final String? cloudinaryUrl;

  // Gemini-provided section percentages (0-100)
  final int skillsMatchPercent;
  final int keyTermsPercent;
  final int atsPercent;

  CVAnalysis({
    required this.score,
    required this.status,
    required this.skills,
    required this.keywords,
    required this.atsReadability,
    required this.suggestions,
    this.fileName,
    this.date,
    this.cloudinaryUrl,
    this.skillsMatchPercent = 80,
    this.keyTermsPercent = 75,
    this.atsPercent = 85,
  });

  factory CVAnalysis.fromJson(Map<String, dynamic> json) {
    return CVAnalysis(
      score: json['score'] ?? 0,
      status: json['status'] ?? 'Low',
      skills: List<String>.from(json['skills'] ?? []),
      keywords: List<String>.from(json['keywords'] ?? []),
      atsReadability: json['atsReadability'] ?? 'Not Checked',
      suggestions: List<Map<String, String>>.from(
        (json['suggestions'] ?? []).map((e) => Map<String, String>.from(e)),
      ),
      fileName: json['fileName'],
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      cloudinaryUrl: json['cloudinaryUrl'],
      skillsMatchPercent: json['skillsMatchPercent'] ?? 80,
      keyTermsPercent: json['keyTermsPercent'] ?? 75,
      atsPercent: json['atsPercent'] ?? 85,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'score': score,
      'status': status,
      'skills': skills,
      'keywords': keywords,
      'atsReadability': atsReadability,
      'suggestions': suggestions,
      'fileName': fileName,
      'date': date?.toIso8601String(),
      'cloudinaryUrl': cloudinaryUrl,
      'skillsMatchPercent': skillsMatchPercent,
      'keyTermsPercent': keyTermsPercent,
      'atsPercent': atsPercent,
    };
  }
}
