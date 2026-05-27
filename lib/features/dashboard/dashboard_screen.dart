import 'package:flutter/material.dart';
import '../../core/widgets/top_app_bar.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/theme_extensions.dart';
import 'widgets/motivation_card.dart';
import 'widgets/next_up_card.dart';
import 'widgets/stat_card.dart';
import 'widgets/task_list.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final List<TaskItem> _tasks = [
    TaskItem(
      title: 'Submit Algorithm Assignment',
      badge: 'Due Today',
      badgeStyle: TaskBadgeStyle.error,
    ),
    TaskItem(
      title: 'Research Paper Draft',
      badge: 'High Priority',
      badgeStyle: TaskBadgeStyle.primary,
    ),
    TaskItem(
      title: 'Prep for Lab Quiz',
      badge: 'Tomorrow',
      badgeStyle: TaskBadgeStyle.neutral,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tasksCount = _tasks.length;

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
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: StatCard(
                    icon: Icons.task_alt_rounded,
                    iconColor: c.secondary,
                    iconBg: c.secondary.withValues(alpha: 0.1),
                    label: 'Tasks',
                    value: '$tasksCount Today',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Task list
            TaskList(
              tasks: _tasks,
              onChanged: () {
                setState(() {});
              },
            ),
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
          'User',
          style: AppTextStyles.headlineLgMobile(color: c.onSurface),
        ),
      ],
    );
  }
}
