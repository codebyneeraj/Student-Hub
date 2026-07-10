import 'package:flutter/material.dart';
import '../../../theme/app_text_styles.dart';
import '../../../theme/theme_extensions.dart';

class TaskItem {
  final String id;
  final String title;
  final String badge;
  final TaskBadgeStyle badgeStyle;
  bool checked;

  TaskItem({
    required this.id,
    required this.title,
    required this.badge,
    required this.badgeStyle,
    this.checked = false,
  });
}

enum TaskBadgeStyle { error, primary, neutral }

class TaskList extends StatefulWidget {
  final List<TaskItem> tasks;
  final Function(TaskItem) onToggled;
  final Function(TaskItem) onDeleted;
  final Function(String title, String badge, TaskBadgeStyle style) onAdded;

  const TaskList({
    super.key,
    required this.tasks,
    required this.onToggled,
    required this.onDeleted,
    required this.onAdded,
  });

  @override
  State<TaskList> createState() => _TaskListState();
}

class _TaskListState extends State<TaskList> {
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'My Tasks',
          style: AppTextStyles.headlineMd(color: c.onSurface),
        ),
        const SizedBox(height: 12),
        if (widget.tasks.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'No tasks yet. Tap + to add one.',
                style: AppTextStyles.bodyMd(color: c.onSurfaceVariant),
              ),
            ),
          ),
        // Task rows with Swipe-to-delete Dismissible support
        ...List.generate(widget.tasks.length, (i) {
          final task = widget.tasks[i];
          return Dismissible(
            key: Key(task.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: c.error.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Icons.delete_sweep_rounded, color: c.error, size: 24),
            ),
            onDismissed: (_) => widget.onDeleted(task),
            child: _TaskRow(
              task: task,
              onChanged: (val) {
                setState(() => task.checked = val ?? false);
                widget.onToggled(task);
              },
            ),
          );
        }),
      ],
    );
  }
}

class _TaskRow extends StatelessWidget {
  final TaskItem task;
  final ValueChanged<bool?> onChanged;

  const _TaskRow({required this.task, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final extra = context.extraColors;

    Color badgeBg;
    Color badgeText;
    switch (task.badgeStyle) {
      case TaskBadgeStyle.error:
        badgeBg = c.errorContainer;
        badgeText = c.onErrorContainer;
        break;
      case TaskBadgeStyle.primary:
        badgeBg = extra.primaryFixed;
        badgeText = extra.onPrimaryFixed;
        break;
      case TaskBadgeStyle.neutral:
        badgeBg = c.surfaceContainerHigh;
        badgeText = c.onSurfaceVariant;
        break;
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
              GestureDetector(
                onTap: () => onChanged(!task.checked),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: task.checked ? c.primary : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: task.checked ? c.primary : c.outlineVariant,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: AnimatedScale(
                        scale: task.checked ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutBack,
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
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

