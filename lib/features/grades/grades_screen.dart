import 'package:flutter/material.dart';
import '../../core/widgets/top_app_bar.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/theme_extensions.dart';
import 'widgets/gpa_ring_card.dart';
import 'widgets/subject_accordion.dart';

class GradesScreen extends StatelessWidget {
  const GradesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final subjects = _buildSubjects(c);

    return Scaffold(
      backgroundColor: c.surface,
      appBar: const StudentHubAppBar(title: 'StudentHub'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // GPA Ring
            const GpaRingCard(),
            const SizedBox(height: 16),
            // Semester Dropdown
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: c.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: c.outlineVariant.withValues(alpha: 0.8),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Semester 5',
                      style: AppTextStyles.labelLg(
                        color: c.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.expand_more_rounded,
                      size: 16,
                      color: c.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Section header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Subject Breakdown',
                  style: AppTextStyles.headlineMd(color: c.onSurface),
                ),
                Icon(Icons.filter_list_rounded,
                    color: c.outline, size: 22),
              ],
            ),
            const SizedBox(height: 14),
            // Accordions
            ...List.generate(subjects.length, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SubjectAccordion(
                  data: subjects[i],
                  initiallyExpanded: false,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  List<SubjectData> _buildSubjects(ColorScheme c) {
    return [
      SubjectData(
        icon: Icons.terminal_rounded,
        iconColor: c.primary,
        iconBg: c.primary.withValues(alpha: 0.1),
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
        iconColor: c.secondary,
        iconBg: c.secondary.withValues(alpha: 0.1),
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
        iconColor: c.tertiary,
        iconBg: c.tertiary.withValues(alpha: 0.1),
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
  }
}
