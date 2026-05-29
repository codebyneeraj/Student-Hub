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

  void _showAddTaskDialog(BuildContext context) {
    final c = context.colors;
    final titleController = TextEditingController();
    String selectedBadge = 'Tomorrow';
    TaskBadgeStyle selectedStyle = TaskBadgeStyle.neutral;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: c.surfaceContainerLow,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(
                  color: c.outlineVariant.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              title: Text(
                'New Task',
                style: AppTextStyles.headlineMd(color: c.onSurface),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: titleController,
                    style: AppTextStyles.bodyLg(color: c.onSurface),
                    decoration: InputDecoration(
                      hintText: 'Enter task title...',
                      hintStyle: AppTextStyles.bodyLg(color: c.onSurfaceVariant.withValues(alpha: 0.7)),
                      filled: true,
                      fillColor: c.surfaceContainerLowest,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: c.outlineVariant),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: c.outlineVariant.withValues(alpha: 0.5)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: c.primary, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Priority / Due Date',
                    style: AppTextStyles.labelLg(color: c.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildPriorityChoice(
                        context: context,
                        label: 'Due Today',
                        style: TaskBadgeStyle.error,
                        selectedColor: c.error,
                        selectedTextColor: c.onError,
                        isSelected: selectedStyle == TaskBadgeStyle.error,
                        onTap: () {
                          setDialogState(() {
                            selectedStyle = TaskBadgeStyle.error;
                            selectedBadge = 'Due Today';
                          });
                        },
                      ),
                      _buildPriorityChoice(
                        context: context,
                        label: 'High Priority',
                        style: TaskBadgeStyle.primary,
                        selectedColor: c.primary,
                        selectedTextColor: c.onPrimary,
                        isSelected: selectedStyle == TaskBadgeStyle.primary,
                        onTap: () {
                          setDialogState(() {
                            selectedStyle = TaskBadgeStyle.primary;
                            selectedBadge = 'High Priority';
                          });
                        },
                      ),
                      _buildPriorityChoice(
                        context: context,
                        label: 'Tomorrow',
                        style: TaskBadgeStyle.neutral,
                        selectedColor: c.onSurfaceVariant,
                        selectedTextColor: c.surfaceContainerLowest,
                        isSelected: selectedStyle == TaskBadgeStyle.neutral,
                        onTap: () {
                          setDialogState(() {
                            selectedStyle = TaskBadgeStyle.neutral;
                            selectedBadge = 'Tomorrow';
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: AppTextStyles.bodyLg(color: c.onSurfaceVariant),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c.primary,
                    foregroundColor: c.onPrimary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    final title = titleController.text.trim();
                    if (title.isNotEmpty) {
                      widget.onAdded(title, selectedBadge, selectedStyle);
                      Navigator.pop(context);
                    }
                  },
                  child: Text(
                    'Create',
                    style: AppTextStyles.bodyLg(color: c.onPrimary).copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildPriorityChoice({
    required BuildContext context,
    required String label,
    required TaskBadgeStyle style,
    required Color selectedColor,
    required Color selectedTextColor,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final c = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? selectedColor : c.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected ? selectedColor : c.outlineVariant.withValues(alpha: 0.8),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelLg(
            color: isSelected ? selectedTextColor : c.onSurfaceVariant,
          ).copyWith(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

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
                'No tasks scheduled! Add some below.',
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
        const SizedBox(height: 8),
        // Add task row
        _AddTaskRow(
          onTap: () => _showAddTaskDialog(context),
        ),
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

class _AddTaskRow extends StatelessWidget {
  final VoidCallback onTap;
  const _AddTaskRow({required this.onTap});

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
        onTap: onTap,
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
