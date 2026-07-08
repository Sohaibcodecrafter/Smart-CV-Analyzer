import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../job_match/data/services/job_match_service.dart';
import 'job_match_results_page.dart';

class JobInputPage extends StatefulWidget {
  final dynamic resumeFile;
  final String? fileName;

  const JobInputPage({super.key, required this.resumeFile, this.fileName});

  @override
  State<JobInputPage> createState() => _JobInputPageState();
}

class _JobInputPageState extends State<JobInputPage> {
  final _jobDescriptionController = TextEditingController();
  final _jobTitleController = TextEditingController();
  final _companyController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isAnalyzing = false;

  @override
  void dispose() {
    _jobDescriptionController.dispose();
    _jobTitleController.dispose();
    _companyController.dispose();
    super.dispose();
  }

  Future<void> _analyzeJobMatch() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authService = Provider.of<AuthService>(context, listen: false);
    if (!authService.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to analyze job matches')),
      );
      return;
    }

    setState(() => _isAnalyzing = true);

    try {
      final analysis = await JobMatchService().analyzeJobMatch(
        resumeFile: widget.resumeFile,
        fileName: widget.fileName,
        jobDescription: _jobDescriptionController.text.trim(),
        jobTitle: _jobTitleController.text.trim().isEmpty
            ? null
            : _jobTitleController.text.trim(),
        company: _companyController.text.trim().isEmpty
            ? null
            : _companyController.text.trim(),
      );

      if (analysis != null) {
        // Save to Firestore for history
        final uid = authService.user!.uid;
        await FirestoreService().addJobMatchResult(uid, analysis.toJson());

        if (mounted) {
          setState(() => _isAnalyzing = false);
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => JobMatchResultsPage(analysis: analysis),
            ),
          );
        }
      } else {
        throw Exception('Could not analyze the job match. Please try again.');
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

  void _pasteFromClipboard() async {
    // This would need clipboard access implementation
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Paste the job description manually for now'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0F172A)
          : const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Job Match Analysis',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E293B).withOpacity(0.5)
                          : Colors.white.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.work_outline,
                            size: 40,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'CV vs Job Match Analysis',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Paste the job description below and get personalized insights',
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark
                                ? AppColors.slate400
                                : AppColors.slate600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Job Title (Optional)
                  TextFormField(
                    controller: _jobTitleController,
                    decoration: InputDecoration(
                      labelText: 'Job Title (Optional)',
                      hintText: 'e.g., Senior Flutter Developer',
                      prefixIcon: const Icon(Icons.work_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      filled: true,
                      fillColor: isDark
                          ? const Color(0xFF1E293B).withOpacity(0.5)
                          : Colors.white.withOpacity(0.7),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Company (Optional)
                  TextFormField(
                    controller: _companyController,
                    decoration: InputDecoration(
                      labelText: 'Company Name (Optional)',
                      hintText: 'e.g., Google, Microsoft, Startup Inc.',
                      prefixIcon: const Icon(Icons.business_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      filled: true,
                      fillColor: isDark
                          ? const Color(0xFF1E293B).withOpacity(0.5)
                          : Colors.white.withOpacity(0.7),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Job Description (Required)
                  TextFormField(
                    controller: _jobDescriptionController,
                    decoration: InputDecoration(
                      labelText: 'Job Description *',
                      hintText: 'Paste the full job posting here...',
                      prefixIcon: const Icon(Icons.description_outlined),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.content_paste),
                        onPressed: _pasteFromClipboard,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      filled: true,
                      fillColor: isDark
                          ? const Color(0xFF1E293B).withOpacity(0.5)
                          : Colors.white.withOpacity(0.7),
                    ),
                    maxLines: 8,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter the job description';
                      }
                      if (value.trim().length < 50) {
                        return 'Please enter a detailed job description (min 50 characters)';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 24),

                  // Quick Tips
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.lightbulb_outline,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Tips for Better Analysis',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '• Include complete job requirements and responsibilities\n'
                          '• Paste skills, qualifications, and experience requirements\n'
                          '• Add company information for personalized cover letters\n'
                          '• The more detailed the job post, the better the analysis',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.slate400
                                : AppColors.slate700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Analyze Button
                  ElevatedButton(
                    onPressed: _isAnalyzing ? null : _analyzeJobMatch,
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
                        Icon(Icons.analytics_outlined),
                        SizedBox(width: 8),
                        Text(
                          'Analyze Job Match',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),

          // Loading Overlay
          if (_isAnalyzing)
            Container(
              color: Colors.black.withOpacity(0.7),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 24),
                    Text(
                      'Analyzing Job Match...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'AI is comparing your CV with job requirements\nand generating a personalized cover letter',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
