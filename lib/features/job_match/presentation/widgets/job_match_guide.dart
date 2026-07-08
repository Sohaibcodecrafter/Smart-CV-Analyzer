import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class JobMatchGuide extends StatelessWidget {
  const JobMatchGuide({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF8B5CF6).withOpacity(0.1),
            AppColors.primary.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.lightbulb_outline,
                  color: Color(0xFF8B5CF6),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'NEW: Job Match Analysis',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF8B5CF6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Get personalized insights on how well your CV matches specific job requirements. Our AI analyzes:',
            style: TextStyle(
              fontSize: 14,
              color: isDark ? AppColors.slate400 : AppColors.slate700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          ...[
            '✨ Compatibility scoring (0-100%)',
            '🎯 Skills matching & gap analysis',
            '💪 Strengths & improvement areas',
            '✍️ Personalized cover letter generation',
            '📋 Application recommendations',
          ].map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                item,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.slate400 : AppColors.slate700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Perfect for job seekers in Pakistan looking to optimize their applications for specific roles!',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppColors.slate400 : AppColors.slate600,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
