import 'package:flutter/material.dart';
import '../../../theme/app_text_styles.dart';
import '../../../theme/theme_extensions.dart';

class _TaskItem {
  final String title;
  final String badge;
  final _BadgeStyle badgeStyle;
  bool checked = false;

  _TaskItem({
    required this.title,
    required this.badge,
    required this.badgeStyle,
  });
}

enum _BadgeStyle { error, primary, neutral }

class TaskList extends StatefulWidget {
  const TaskList({super.key});

  @override
  State<TaskList> createState() => _TaskListState();
}

class _TaskListState extends State<TaskList> {
  final List<_TaskItem> _tasks = [
    _TaskItem(
      title: 'Submit Algorithm Assignment',
      badge: 'Due Today',
      badgeStyle: _BadgeStyle.error,
    ),
    _TaskItem(
      title: 'Research Paper Draft',
      badge: 'High Priority',
      badgeStyle: _BadgeStyle.primary,
    ),
    _TaskItem(
      title: 'Prep for Lab Quiz',
      badge: 'Tomorrow',
      badgeStyle: _BadgeStyle.neutral,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'My Tasks',
              style: AppTextStyles.headlineMd(color: c.onSurface),
            ),
            Icon(
              Icons.more_horiz_rounded,
              color: c.onSurfaceVariant,
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Task rows
        ...List.generate(_tasks.length, (i) {
          final task = _tasks[i];
          return _TaskRow(
            task: task,
            onChanged: (val) => setState(() => task.checked = val ?? false),
          );
        }),
        const SizedBox(height: 8),
        // Add task row
        _AddTaskRow(),
      ],
    );
  }
}

class _TaskRow extends StatelessWidget {
  final _TaskItem task;
  final ValueChanged<bool?> onChanged;

  const _TaskRow({required this.task, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final extra = context.extraColors;

    // Resolve badge colors based on style
    Color badgeBg;
    Color badgeText;
    switch (task.badgeStyle) {
      case _BadgeStyle.error:
        badgeBg = c.errorContainer;
        badgeText = c.onErrorContainer;
      case _BadgeStyle.primary:
        badgeBg = extra.primaryFixed;
        badgeText = extra.onPrimaryFixed;
      case _BadgeStyle.neutral:
        badgeBg = c.surfaceContainerHigh;
        badgeText = c.onSurfaceVariant;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: c.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: c.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: task.checked,
                  onChanged: onChanged,
                  activeColor: c.primary,
                  shape: const CircleBorder(),
                  side: BorderSide(
                    color: c.outlineVariant,
                    width: 1.5,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  task.title,
                  style: AppTextStyles.bodyLg(
                    color: task.checked
                        ? c.onSurfaceVariant
                        : c.onSurface,
                  ).copyWith(
                    decoration:
                        task.checked ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  task.badge,
                  style: AppTextStyles.labelLg(color: badgeText),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddTaskRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: c.outlineVariant.withValues(alpha: 0.6),
          style: BorderStyle.solid,
          width: 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.add_rounded, color: c.primary, size: 22),
              const SizedBox(width: 12),
              Text(
                'Add Task',
                style: AppTextStyles.bodyMd(
                  color: c.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
