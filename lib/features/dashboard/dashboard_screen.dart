import 'package:flutter/material.dart';
import '../../core/widgets/top_app_bar.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/theme_extensions.dart';
import 'widgets/motivation_card.dart';
import 'widgets/next_up_card.dart';
import 'widgets/stat_card.dart';
import 'widgets/task_list.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final extra = context.extraColors;
    return Scaffold(
      backgroundColor: c.surface,
      appBar: const StudentHubAppBar(title: 'StudentHub'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting
            _GreetingHeader(),
            const SizedBox(height: 12),
            // Motivation card (full width)
            const MotivationCard(),
            const SizedBox(height: 10),
            // Next Up card (full width)
            const NextUpCard(),
            const SizedBox(height: 10),
            // Stats row (2-column)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: StatCard(
                    icon: Icons.school_rounded,
                    iconColor: c.primary,
                    iconBg: c.primary.withValues(alpha: 0.1),
                    label: 'Current CGPA',
                    value: '8.5',
                    footer: Row(
                      children: [
                        Icon(
                          Icons.trending_up_rounded,
                          color: extra.success,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '+0.2 this sem',
                          style: AppTextStyles.labelLg(
                            color: extra.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: StatCard(
                    icon: Icons.event_busy_rounded,
                    iconColor: c.error,
                    iconBg: c.error.withValues(alpha: 0.1),
                    label: 'Deadlines',
                    value: '3 Today',
                    footer: GestureDetector(
                      onTap: () {},
                      child: Text(
                        'View tasks',
                        style: AppTextStyles.labelLg(
                          color: c.primary,
                        ).copyWith(
                          decoration: TextDecoration.underline,
                          decorationColor: c.primary,
                          decorationThickness: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Task list
            const TaskList(),
          ],
        ),
      ),
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning,'
        : hour < 17
            ? 'Good afternoon,'
            : 'Good evening,';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: AppTextStyles.labelLg(color: c.onSurfaceVariant)
              .copyWith(letterSpacing: 0.5),
        ),
        const SizedBox(height: 2),
        Text(
          'Neeraj',
          style: AppTextStyles.headlineLgMobile(color: c.onSurface),
        ),
      ],
    );
  }
}
