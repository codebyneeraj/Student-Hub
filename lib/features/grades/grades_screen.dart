import 'package:flutter/material.dart';
import '../../core/widgets/top_app_bar.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_text_styles.dart';
import 'widgets/gpa_ring_card.dart';
import 'widgets/subject_accordion.dart';

class GradesScreen extends StatelessWidget {
  const GradesScreen({super.key});

  static final _subjects = [
    SubjectData(
      icon: Icons.terminal_rounded,
      iconColor: AppColors.primary,
      iconBg: AppColors.primary.withValues(alpha: 0.1),
      name: 'Algorithm Design',
      code: 'CS301 \u2022 Dr. Aris',
      totalScore: 85,
      maxTotal: 100,
      breakdown: [
        SubjectScore(label: 'Sessional Exams', score: 25, maxScore: 30),
        SubjectScore(label: 'Practical & Lab', score: 18, maxScore: 20),
        SubjectScore(label: 'Final Examination', score: 42, maxScore: 50),
      ],
    ),
    SubjectData(
      icon: Icons.settings_ethernet_rounded,
      iconColor: AppColors.secondary,
      iconBg: AppColors.secondary.withValues(alpha: 0.1),
      name: 'Operating Systems',
      code: 'CS304 \u2022 Prof. Miller',
      totalScore: 92,
      maxTotal: 100,
      breakdown: [
        SubjectScore(label: 'Sessional Exams', score: 28, maxScore: 30),
        SubjectScore(label: 'Practical & Lab', score: 19, maxScore: 20),
        SubjectScore(label: 'Final Examination', score: 45, maxScore: 50),
      ],
    ),
    SubjectData(
      icon: Icons.storage_rounded,
      iconColor: AppColors.tertiary,
      iconBg: AppColors.tertiary.withValues(alpha: 0.1),
      name: 'Database Systems',
      code: 'CS302 \u2022 Dr. Watson',
      totalScore: 78,
      maxTotal: 100,
      breakdown: [
        SubjectScore(
            label: 'Final breakdown not yet published.', score: 0, maxScore: 1),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const StudentHubAppBar(title: 'StudentHub'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // GPA Ring
            const GpaRingCard(),
            const SizedBox(height: 24),
            // Section header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Subject Breakdown',
                  style: AppTextStyles.headlineMd(color: AppColors.onSurface),
                ),
                const Icon(Icons.filter_list_rounded,
                    color: AppColors.outline, size: 22),
              ],
            ),
            const SizedBox(height: 14),
            // Accordions
            ...List.generate(_subjects.length, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SubjectAccordion(
                  data: _subjects[i],
                  initiallyExpanded: i == 0,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
