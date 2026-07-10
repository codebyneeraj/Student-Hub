import 'package:flutter/material.dart';
import '../../core/widgets/top_app_bar.dart';
import '../../core/services/supabase_service.dart';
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
  List<TaskItem> _tasks = [];
  String _studentName = 'Student';
  String _branch = '';
  double _cgpa = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  int _getPointsForGrade(String grade) {
    switch (grade.toUpperCase().trim()) {
      case 'O': return 10;
      case 'A+': return 10;
      case 'A': return 9;
      case 'B+': return 8;
      case 'B': return 7;
      case 'C+': return 6;
      case 'C': return 5;
      case 'D': return 4;
      default: return 0;
    }
  }

  double _calculateCgpa(List<Map<String, dynamic>> subjects) {
    double totalWeightedPoints = 0.0;
    double totalCredits = 0.0;

    for (var sub in subjects) {
      final grade = sub['letter_grade']?.toString().toUpperCase().trim();
      if (grade == null || grade.isEmpty || grade == '-' || grade == 'S' || grade == 'Z' || grade == 'X') {
        // Exclude audit, non-credit, and blank/uncompleted courses
        continue;
      }

      final double credits = double.tryParse(sub['credits']?.toString() ?? '0') ?? 0.0;
      final int points = _getPointsForGrade(grade);

      // F grade has 0 points, but its credits are still included in the denominator
      totalWeightedPoints += points * credits;
      totalCredits += credits;
    }

    if (totalCredits == 0.0) return 0.0;
    return totalWeightedPoints / totalCredits;
  }

  Future<void> _loadDashboardData() async {
    final user = SupabaseService.instance.currentUser;
    if (user == null) return;

    try {
      // 1. Fetch Profile Info
      final profile = await SupabaseService.instance.getProfile(user.id);
      double cachedCgpa = 0.0;
      if (profile != null) {
        final fullName = profile['full_name'] as String? ?? 'Student';
        _studentName = fullName.split(' ')[0]; // Use first name
        _branch = profile['branch'] as String? ?? '';
        cachedCgpa = double.tryParse((profile['cgpa'] ?? 0.0).toString()) ?? 0.0;
      }

      // 2. Fetch all subjects to calculate dynamic overall CGPA
      final dbSubjects = await SupabaseService.instance.getAllSubjects(user.id);
      final double computedCgpa = _calculateCgpa(dbSubjects);

      // Trigger asynchronous database update if calculated CGPA differs from cached DB value
      if (computedCgpa != cachedCgpa) {
        // Fire and forget
        SupabaseService.instance.updateProfileCgpa(user.id, computedCgpa).catchError((_) {});
      }

      // 3. Fetch Tasks list
      final dbTasks = await SupabaseService.instance.getTasks(user.id);
      final List<TaskItem> loadedTasks = dbTasks.map((t) {
        // Map badge style string to enum
        TaskBadgeStyle style = TaskBadgeStyle.neutral;
        final String dbStyle = t['badge_style'] ?? 'neutral';
        if (dbStyle == 'error') {
          style = TaskBadgeStyle.error;
        } else if (dbStyle == 'primary') {
          style = TaskBadgeStyle.primary;
        }

        return TaskItem(
          id: t['id'],
          title: t['title'] ?? '',
          badge: t['badge'] ?? 'Tomorrow',
          badgeStyle: style,
          checked: t['is_checked'] ?? false,
        );
      }).toList();

      if (mounted) {
        setState(() {
          _tasks = loadedTasks;
          _cgpa = computedCgpa;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleTaskAdded(String title, String badge, TaskBadgeStyle style) async {
    final user = SupabaseService.instance.currentUser;
    if (user == null) return;

    // Convert enum to string
    String dbStyle = 'neutral';
    if (style == TaskBadgeStyle.error) {
      dbStyle = 'error';
    } else if (style == TaskBadgeStyle.primary) {
      dbStyle = 'primary';
    }

    try {
      final newTaskMap = await SupabaseService.instance.addTask(
        userId: user.id,
        title: title,
        badge: badge,
        badgeStyle: dbStyle,
      );

      setState(() {
        _tasks.add(
          TaskItem(
            id: newTaskMap['id'],
            title: title,
            badge: badge,
            badgeStyle: style,
            checked: false,
          ),
        );
      });
    } catch (_) {}
  }

  Future<void> _handleTaskToggled(TaskItem item) async {
    try {
      await SupabaseService.instance.toggleTask(item.id, item.checked);
    } catch (_) {}
  }

  Future<void> _handleTaskDeleted(TaskItem item) async {
    try {
      await SupabaseService.instance.deleteTask(item.id);
      setState(() {
        _tasks.removeWhere((t) => t.id == item.id);
      });
    } catch (_) {}
  }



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
                      _handleTaskAdded(title, selectedBadge, selectedStyle);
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

  Widget _buildFloatingActionButton(BuildContext context) {
    final c = context.colors;
    return FloatingActionButton(
      onPressed: () => _showAddTaskDialog(context),
      backgroundColor: c.primary,
      foregroundColor: c.onPrimary,
      shape: const CircleBorder(),
      child: const Icon(
        Icons.add_rounded,
        size: 28,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tasksCount = _tasks.where((t) => !t.checked).length;
    // Bottom nav bar height + system padding for correct FAB/menu positioning
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    // Assume bottom nav bar is ~65px tall (standard)
    const bottomNavHeight = 65.0;
    final fabBottom = bottomNavHeight + bottomPadding + 6.0;

    return Stack(
      children: [
        // --- Scaffold (AppBar + body + bottom nav live here) ---
        Scaffold(
          backgroundColor: c.surface,
          // No appBar: here — we use SliverAppBar inside CustomScrollView
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadDashboardData,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      // Scrollable app bar — disappears as you scroll down
                      SliverAppBar(
                        titleSpacing: 20,
                        backgroundColor: c.surface,
                        surfaceTintColor: Colors.transparent,
                        elevation: 0,
                        scrolledUnderElevation: 0,
                        automaticallyImplyLeading: false,
                        floating: true,
                        snap: true,
                        expandedHeight: 60,
                        title: Text(
                           'StudentHub',
                          style: AppTextStyles.headlineLgMobile(color: c.primary),
                        ),
                        actions: const [
                          Padding(
                            padding: EdgeInsets.only(right: 20),
                            child: AppBarMenuButton(),
                          ),
                        ],
                      ),
                      // Page content as a sliver
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          20, 8, 20, fabBottom + 16,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            _GreetingHeader(name: _studentName, branch: _branch),
                            const SizedBox(height: 12),
                            const MotivationCard(),
                            const SizedBox(height: 10),
                            const NextUpCard(),
                            const SizedBox(height: 10),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: StatCard(
                                    icon: Icons.school_rounded,
                                    iconColor: c.onSurface,
                                    iconBg: c.onSurfaceVariant.withValues(alpha: 0.08),
                                    label: 'CGPA',
                                    value: _cgpa > 0.0
                                        ? _cgpa.toStringAsFixed(2)
                                        : '—',
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: StatCard(
                                    icon: Icons.task_alt_rounded,
                                    iconColor: c.onSurface,
                                    iconBg: c.onSurfaceVariant.withValues(alpha: 0.08),
                                    label: 'Active Tasks',
                                    value: '$tasksCount left',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            TaskList(
                              tasks: _tasks,
                              onAdded: _handleTaskAdded,
                              onToggled: _handleTaskToggled,
                              onDeleted: _handleTaskDeleted,
                            ),
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),
        ),

        // --- FAB (correct bottom offset) ---
        Positioned(
          right: 16,
          bottom: fabBottom,
          child: _buildFloatingActionButton(context),
        ),
      ],
    );
  }
}


class _GreetingHeader extends StatelessWidget {
  final String name;
  final String branch;

  const _GreetingHeader({required this.name, required this.branch});

  String _getBranchDisplay(String rawBranch) {
    switch (rawBranch.trim()) {
      case 'Computer': return 'CSE';
      case 'Electronics': return 'ECE';
      case 'Mechanical': return 'Mech';
      case 'Civil': return 'Civil';
      case 'Electrical': return 'EE';
      default: return rawBranch;
    }
  }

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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: AppTextStyles.labelLg(color: c.onSurfaceVariant)
                      .copyWith(letterSpacing: 0.5),
                ),
                const SizedBox(height: 2),
                Text(
                  name,
                  style: AppTextStyles.headlineLgMobile(color: c.onSurface),
                ),
              ],
            ),
            if (branch.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: c.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.primary.withValues(alpha: 0.15)),
                ),
                child: Text(
                  _getBranchDisplay(branch),
                  style: AppTextStyles.labelLg(color: c.primary)
                      .copyWith(fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
