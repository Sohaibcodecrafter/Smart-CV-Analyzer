import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smartcvanalyazer/core/constants/app_colors.dart';
import 'package:smartcvanalyazer/core/services/auth_service.dart';
import 'package:smartcvanalyazer/core/services/firestore_service.dart';
import 'package:smartcvanalyazer/features/analysis/data/models/cv_analysis_model.dart';
import 'package:smartcvanalyazer/features/analysis/data/services/analyzer_service.dart';
import 'package:smartcvanalyazer/features/analysis/presentation/pages/analysis_details_page.dart';
import 'package:smartcvanalyazer/features/job_match/presentation/pages/job_input_page.dart';
import 'package:smartcvanalyazer/features/job_match/presentation/widgets/job_match_guide.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  bool _isAnalyzing = false;

  Future<void> _pickAndAnalyzeForJobMatch() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    if (!authService.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to analyze job matches')),
      );
      return;
    }

    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
      withData: true, // Important: This ensures bytes are available on web
    );

    if (result != null) {
      // Additional web-specific validation
      final fileSize = result.files.single.size;
      const maxSizeBytes = 10 * 1024 * 1024; // 10MB

      if (fileSize > maxSizeBytes) {
        if (mounted) {
          _showErrorDialog(
            'File Too Large',
            'Please select a file smaller than 10MB. Current file size: ${(fileSize / (1024 * 1024)).toStringAsFixed(1)}MB',
          );
        }
        return;
      }

      // Navigate to job input page
      if (mounted) {
        dynamic fileData;
        String? actualFileName;

        if (kIsWeb) {
          fileData = result.files.single.bytes;
          actualFileName = result.files.single.name;
        } else {
          fileData = File(result.files.single.path!);
          actualFileName = result.files.single.name;
        }

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>
                JobInputPage(resumeFile: fileData, fileName: actualFileName),
          ),
        );
      }
    }
  }

  Future<void> _pickAndAnalyze() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    if (!authService.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to analyze your CV')),
      );
      return;
    }

    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
      withData: true, // Important: This ensures bytes are available on web
    );

    if (result != null) {
      final fileName = result.files.single.name.toLowerCase();

      // Basic Validation: Ensure the word 'cv' or 'resume' is present in the filename
      // This prevents users from uploading random photos or general documents.
      if (!fileName.contains('cv') && !fileName.contains('resume')) {
        if (mounted) {
          _showErrorDialog(
            'Invalid File',
            'Please make sure you are uploading a formal CV or Resume. The file name should contain "CV" or "Resume".',
          );
        }
        return;
      }

      // Additional web-specific validation
      final fileSize = result.files.single.size;
      const maxSizeBytes = 10 * 1024 * 1024; // 10MB

      if (fileSize > maxSizeBytes) {
        if (mounted) {
          _showErrorDialog(
            'File Too Large',
            'Please select a file smaller than 10MB. Current file size: ${(fileSize / (1024 * 1024)).toStringAsFixed(1)}MB',
          );
        }
        return;
      }

      if (kIsWeb) {
        debugPrint(
          'Web: File selected - ${result.files.single.name} '
          '(${(fileSize / 1024).toStringAsFixed(1)}KB)',
        );
      }

      setState(() => _isAnalyzing = true);

      try {
        CVAnalysis? analysis;

        // Handle web vs mobile differently
        if (kIsWeb) {
          // Web: Use bytes from FilePickerResult
          final fileBytes = result.files.single.bytes;
          if (fileBytes == null) {
            throw Exception('Could not read file data on web');
          }
          analysis = await AnalyzerService().analyzeResume(
            fileBytes,
            fileName: result.files.single.name,
          );
        } else {
          // Mobile: Use File path
          final filePath = result.files.single.path;
          if (filePath == null) {
            throw Exception('Could not access file path on mobile');
          }
          File file = File(filePath);
          analysis = await AnalyzerService().analyzeResume(file);
        }

        if (analysis != null) {
          final uid = authService.user!.uid;
          await FirestoreService().addAnalysisResult(uid, analysis.toJson());

          if (mounted) {
            setState(() => _isAnalyzing = false);
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => AnalysisDetailsPage(analysis: analysis!),
              ),
            );
          }
        } else {
          throw Exception(
            'The AI could not read this CV. Please check the file format.',
          );
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isAnalyzing = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    }
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final authService = Provider.of<AuthService>(context);

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text.rich(
                TextSpan(
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                  children: [
                    const TextSpan(text: 'Optimize Your '),
                    TextSpan(
                      text: 'Career',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Upload your CV (PDF/DOCX) for a professional AI assessment, or analyze how well any document matches specific job opportunities.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: isDark ? AppColors.slate400 : AppColors.slate600,
                ),
              ),
              const SizedBox(height: 40),

              // Job Match Guide
              const JobMatchGuide(),

              const SizedBox(height: 32),

              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E293B).withOpacity(0.5)
                      : Colors.white.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.2),
                          width: 2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.05),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.cloud_upload_outlined,
                              size: 40,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Drop your Resume/CV here',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : AppColors.slate900,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Accepted: PDF, DOCX (Max 10MB)',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.slate500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _isAnalyzing ? null : _pickAndAnalyze,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.upload_file_outlined),
                          SizedBox(width: 8),
                          Text(
                            'Select Document',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isAnalyzing
                          ? null
                          : _pickAndAnalyzeForJobMatch,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B5CF6),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.work_outline),
                          SizedBox(width: 8),
                          Text(
                            'Job Match Analysis',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              if (authService.isAuthenticated) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent Scans',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(onPressed: () {}, child: const Text('View All')),
                  ],
                ),
                const SizedBox(height: 16),
                StreamBuilder<QuerySnapshot>(
                  stream: FirestoreService().getCVHistory(
                    authService.user!.uid,
                  ),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(child: Text('No scans found.'));
                    }

                    return Column(
                      children: snapshot.data!.docs.take(3).map((doc) {
                        final analysis = CVAnalysis.fromJson(
                          doc.data() as Map<String, dynamic>,
                        );
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildRecentScanItem(
                            context,
                            analysis,
                            isDark,
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
              const SizedBox(height: 100),
            ],
          ),
        ),
        if (_isAnalyzing)
          Container(
            color: Colors.black.withOpacity(0.6),
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 24),
                  Text(
                    'AI Analyzing your Career Path...',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'This is taking longer to ensure high accuracy',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRecentScanItem(
    BuildContext context,
    CVAnalysis analysis,
    bool isDark,
  ) {
    final String dateStr = analysis.date != null
        ? "${analysis.date!.day}/${analysis.date!.month}"
        : "Recently";

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => AnalysisDetailsPage(analysis: analysis),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.slate900 : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.description,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    analysis.fileName ?? "Resume.pdf",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    'Score generated on $dateStr',
                    style: TextStyle(fontSize: 11, color: AppColors.slate500),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${analysis.score}%',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF10B981),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
