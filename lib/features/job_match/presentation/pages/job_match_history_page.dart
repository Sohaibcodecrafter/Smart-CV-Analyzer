import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../job_match/data/models/job_match_model.dart';
import 'job_match_results_page.dart';

class JobMatchHistoryPage extends StatelessWidget {
  const JobMatchHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final authService = Provider.of<AuthService>(context);

    if (!authService.isAuthenticated) {
      return const Scaffold(
        body: Center(
          child: Text('Please log in to view your job match history'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0F172A)
          : const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Job Match History',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirestoreService().getJobMatchHistory(authService.user!.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState(context, isDark);
          }

          final matches = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: matches.length,
            itemBuilder: (context, index) {
              final matchData = matches[index].data() as Map<String, dynamic>;
              final analysis = JobMatchAnalysis.fromJson(matchData);

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildJobMatchCard(context, analysis, isDark),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.work_history_outlined,
                size: 60,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'No Job Matches Yet',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Upload your CV and analyze job matches to see your compatibility scores and personalized cover letters here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: isDark ? AppColors.slate400 : AppColors.slate600,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Analyze Your First Job Match',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJobMatchCard(
    BuildContext context,
    JobMatchAnalysis analysis,
    bool isDark,
  ) {
    final String dateStr = analysis.date != null
        ? "${analysis.date!.day}/${analysis.date!.month}/${analysis.date!.year}"
        : "Recently";

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => JobMatchResultsPage(analysis: analysis),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF1E293B).withOpacity(0.5)
              : Colors.white.withOpacity(0.7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Color(
              int.parse(analysis.compatibilityColor.replaceFirst('#', '0xFF')),
            ).withOpacity(0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Match Score Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Color(
                      int.parse(
                        analysis.compatibilityColor.replaceFirst('#', '0xFF'),
                      ),
                    ).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${analysis.compatibilityScore}% Match',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(
                        int.parse(
                          analysis.compatibilityColor.replaceFirst('#', '0xFF'),
                        ),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  analysis.recommendationIcon,
                  style: const TextStyle(fontSize: 20),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Job Details
            if (analysis.jobTitle != null)
              Text(
                analysis.jobTitle!,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

            if (analysis.company != null)
              Text(
                analysis.company!,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? AppColors.slate400 : AppColors.slate600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

            const SizedBox(height: 8),

            // Recommendation
            Text(
              analysis.applicationRecommendation,
              style: TextStyle(
                fontSize: 13,
                color: Color(
                  int.parse(
                    analysis.compatibilityColor.replaceFirst('#', '0xFF'),
                  ),
                ),
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 12),

            // Skills Summary
            if (analysis.matchingSkills.isNotEmpty) ...[
              Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 16,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${analysis.matchingSkills.length} matching skills',
                    style: const TextStyle(fontSize: 12, color: Colors.green),
                  ),
                  const SizedBox(width: 16),
                  if (analysis.missingSkills.isNotEmpty) ...[
                    Icon(
                      Icons.warning_amber_outlined,
                      size: 16,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${analysis.missingSkills.length} to develop',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ],
              ),
            ],

            const SizedBox(height: 12),

            // Date & Actions
            Row(
              children: [
                Icon(
                  Icons.schedule,
                  size: 14,
                  color: isDark ? AppColors.slate500 : AppColors.slate400,
                ),
                const SizedBox(width: 4),
                Text(
                  'Analyzed on $dateStr',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.slate500 : AppColors.slate400,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: isDark ? AppColors.slate500 : AppColors.slate400,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
