import 'package:flutter/material.dart';
import '../../core/widgets/top_app_bar.dart';
import '../../core/services/supabase_service.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/theme_extensions.dart';
import 'widgets/gpa_ring_card.dart';
import 'widgets/subject_accordion.dart';

class GradesScreen extends StatefulWidget {
  final bool isActive;
  const GradesScreen({super.key, this.isActive = false});

  @override
  State<GradesScreen> createState() => _GradesScreenState();
}

class _GradesScreenState extends State<GradesScreen> {
  List<Map<String, dynamic>> _semesters = [];
  Map<String, dynamic>? _selectedSemester;
  List<Map<String, dynamic>> _subjects = [];
  List<SubjectCardData> _consolidatedSubjects = [];

  bool _isLoadingSemesters = true;
  bool _isLoadingSubjects = false;
  int _currentSemesterNum = 1; // Authoritative value from profiles.current_semester

  @override
  void initState() {
    super.initState();
    _loadSemesters();
  }

  Future<void> _loadSemesters() async {
    final user = SupabaseService.instance.currentUser;
    if (user == null) {
      if (mounted) {
        setState(() {
          _isLoadingSemesters = false;
        });
      }
      return;
    }

    try {
      // Fetch authoritative current semester from profile (single source of truth)
      final profile = await SupabaseService.instance.getProfile(user.id);
      _currentSemesterNum = profile?['current_semester'] as int? ?? 1;

      final dbSemesters = await SupabaseService.instance.getSemesters(user.id);
      
      // Sort chronologically ascending (Semester 1 to Semester 8)
      dbSemesters.sort((a, b) => (a['number'] as num).compareTo(b['number'] as num));

      if (dbSemesters.isNotEmpty) {
        // Autoselect the semester for which the latest grades are available (non-null gpa).
        // Since dbSemesters is sorted chronologically ascending, the last one with non-null gpa is the latest.
        // If no grades are available, fallback to the student's actual active/current semester, and then the first semester.
        final defaultSem = dbSemesters.lastWhere(
          (s) => s['gpa'] != null,
          orElse: () => dbSemesters.firstWhere(
            (s) => s['is_current'] == true,
            orElse: () => dbSemesters.first,
          ),
        );

        if (mounted) {
          setState(() {
            _semesters = dbSemesters;
            _selectedSemester = defaultSem;
            _isLoadingSemesters = false;
            _isLoadingSubjects = true;
          });
        }

        await _loadSubjectsData(defaultSem, autoSyncIfEmpty: true);
      } else {
        if (mounted) {
          setState(() {
            _isLoadingSemesters = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingSemesters = false;
          _isLoadingSubjects = false;
        });
      }
    }
  }

  // Load subjects. If autoSyncIfEmpty is true and no grades are found in the DB, it triggers portal sync.
  Future<void> _loadSubjectsData(Map<String, dynamic> semester, {bool autoSyncIfEmpty = true}) async {
    final user = SupabaseService.instance.currentUser;
    if (user == null) return;

    final themeColors = context.colors;
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    try {
      var dbSubjects = await SupabaseService.instance.getSubjectsWithBreakdown(
        user.id,
        semester['id'],
      );

      // Auto-populate course list on first viewing of a semester from canonical branch_subjects reference table
      if (dbSubjects.isEmpty) {
        final profile = await SupabaseService.instance.getProfile(user.id);
        if (profile != null) {
          final String branch = profile['branch'] ?? 'Computer';
          final int semNum = semester['number'] as int? ?? 1;

          // Bootstrap standard subjects for this semester
          await SupabaseService.instance.bootstrapSubjectsForSemester(user.id, semNum, branch);

          // Re-query database after bootstrapping subjects
          dbSubjects = await SupabaseService.instance.getSubjectsWithBreakdown(
            user.id,
            semester['id'],
          );
        }
      }

      final cards = consolidateSubjects(dbSubjects, themeColors);

      if (mounted) {
        setState(() {
          _subjects = dbSubjects;
          _consolidatedSubjects = cards;
          _isLoadingSubjects = false;
        });
      }

      // Check if grades are not in database (empty subjects list or all grades are null/empty)
      final bool hasNoGrades = dbSubjects.isEmpty || dbSubjects.every((sub) {
        final grade = sub['letter_grade']?.toString().trim();
        return grade == null || grade.isEmpty || grade == '-';
      });

      // Bounded Sync: Strictly forbid triggering scraper script automatically for current & future semesters (grades not published yet)
      // Uses _currentSemesterNum (from profiles table) as the single source of truth
      final int currentSemesterNum = _currentSemesterNum;
      final int selectedSemesterNum = semester['number'] as int? ?? 1;

      if (hasNoGrades && autoSyncIfEmpty && selectedSemesterNum < currentSemesterNum) {
        // Trigger scraping script automatically since records are missing and semester is completed/published
        await _syncWithPortal();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingSubjects = false;
        });
      }
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text('Failed to load grades: $e'),
          backgroundColor: themeColors.error,
        ),
      );
    }
  }

  // Refresh: Reloads semesters, re-fetches profile for semester changes, and allows auto-sync for completed semesters
  Future<void> _handleRefresh() async {
    final user = SupabaseService.instance.currentUser;
    if (user == null || _selectedSemester == null) return;

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final themeColors = context.colors;

    try {
      // Re-fetch authoritative current semester from profile to detect changes
      final profile = await SupabaseService.instance.getProfile(user.id);
      _currentSemesterNum = profile?['current_semester'] as int? ?? _currentSemesterNum;

      final dbSemesters = await SupabaseService.instance.getSemesters(user.id);
      dbSemesters.sort((a, b) => (a['number'] as num).compareTo(b['number'] as num));

      Map<String, dynamic>? updatedSem;
      if (dbSemesters.isNotEmpty) {
        updatedSem = dbSemesters.firstWhere(
          (s) => s['id'] == _selectedSemester!['id'],
          orElse: () => _selectedSemester!,
        );
      }

      if (mounted) {
        // Allow auto-sync on refresh so completed semesters with missing grades get scraped
        await _loadSubjectsData(updatedSem ?? _selectedSemester!, autoSyncIfEmpty: true);
      }

      if (mounted) {
        setState(() {
          _semesters = dbSemesters;
          if (updatedSem != null) {
            _selectedSemester = updatedSem;
          }
        });
      }
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text('Failed to refresh data: $e'),
          backgroundColor: themeColors.error,
        ),
      );
    }
  }

  // Explicit cloud sync: Triggers eAkadamik scraper Edge Function
  Future<void> _syncWithPortal() async {
    final user = SupabaseService.instance.currentUser;
    if (user == null || _selectedSemester == null) return;

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final themeColors = context.colors;

    setState(() {
      _isLoadingSubjects = true;
    });

    try {
      // 1. Fetch user roll number
      final profile = await SupabaseService.instance.getProfile(user.id);
      final rollNumber = profile?['roll_number'] as String?;
      final activeSemesterNum = _selectedSemester!['number'] as int?;

      if (rollNumber != null && activeSemesterNum != null) {
        // Use _currentSemesterNum (from profiles table) as the single source of truth
        final int currentSemesterNum = _currentSemesterNum;

        // Manual Sync Bounding Guard: strictly forbid scraping current & future semesters (results not published yet)
        if (activeSemesterNum >= currentSemesterNum) {
          scaffoldMessenger.showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Grades not published yet for Semester $activeSemesterNum.',
                      style: TextStyle(color: themeColors.onError),
                    ),
                  ),
                ],
              ),
              backgroundColor: themeColors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
          setState(() {
            _isLoadingSubjects = false;
          });
          return;
        }

        // 2. Invoke scraper edge function
        final syncResult = await SupabaseService.instance.syncGradesFromPortal(
          rollNumber: rollNumber,
          semester: activeSemesterNum,
        );

        if (syncResult == null) {
          scaffoldMessenger.showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error_outline_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Portal sync failed. Check credentials or try again later.',
                      style: TextStyle(color: themeColors.onError),
                    ),
                  ),
                ],
              ),
              backgroundColor: themeColors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        } else {
          scaffoldMessenger.showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: themeColors.onPrimaryContainer, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Academic records synced from portal successfully!'),
                  ),
                ],
              ),
              backgroundColor: themeColors.primaryContainer,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      }

      // 3. Reload semesters to get updated GPA/rank
      final dbSemesters = await SupabaseService.instance.getSemesters(user.id);
      dbSemesters.sort((a, b) => (a['number'] as num).compareTo(b['number'] as num));

      Map<String, dynamic>? updatedSem;
      if (dbSemesters.isNotEmpty) {
        updatedSem = dbSemesters.firstWhere(
          (s) => s['id'] == _selectedSemester!['id'],
          orElse: () => _selectedSemester!,
        );
      }

      if (mounted) {
        // Pass autoSyncIfEmpty: false to avoid endless recursion after sync finishes
        await _loadSubjectsData(updatedSem ?? _selectedSemester!, autoSyncIfEmpty: false);
      }

      if (mounted) {
        setState(() {
          _semesters = dbSemesters;
          if (updatedSem != null) {
            _selectedSemester = updatedSem;
          }
        });
      }
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text('Sync error: $e'),
          backgroundColor: themeColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _pulseSkeletonLoadingEnd();
        });
      }
    }
  }

  void _pulseSkeletonLoadingEnd() {
    _isLoadingSubjects = false;
  }

  // ─── Core Grouping, Consolidating, and Pairing Logic ───
  List<SubjectCardData> consolidateSubjects(
      List<Map<String, dynamic>> rawSubjects, ColorScheme c) {
    
    String getBaseName(String fullName) {
      return fullName
          .replaceAll(RegExp(r'\s*\(P\)$'), '')
          .replaceAll(RegExp(r'\s*\(Practical\)$'), '')
          .trim();
    }

    bool checkIsPractical(String fullName) {
      return fullName.endsWith(' (P)') || fullName.endsWith(' (Practical)');
    }

    IconData mapIconName(String? name) {
      switch (name) {
        case 'terminal_rounded': return Icons.terminal_rounded;
        case 'settings_ethernet_rounded': return Icons.settings_ethernet_rounded;
        case 'storage_rounded': return Icons.storage_rounded;
        case 'science_rounded': return Icons.science_rounded;
        case 'calculate_rounded': return Icons.calculate_rounded;
        case 'school_rounded': return Icons.school_rounded;
        default: return Icons.book_rounded;
      }
    }

    int getPointsForGrade(String grade) {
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

    final Map<String, List<Map<String, dynamic>>> groups = {};
    for (var sub in rawSubjects) {
      final baseName = getBaseName(sub['name'] ?? '');
      groups.putIfAbsent(baseName, () => []).add(sub);
    }

    final List<SubjectCardData> cards = [];

    for (var entry in groups.entries) {
      final baseName = entry.key;
      final items = entry.value;

      final firstItem = items.first;
      final iconName = firstItem['icon_name'] as String?;
      final icon = mapIconName(iconName);

      final iconColor = baseName.toLowerCase().contains('math') || baseName.toLowerCase().contains('calculus')
          ? c.primary
          : baseName.toLowerCase().contains('chem') || baseName.toLowerCase().contains('phys')
              ? c.secondary
              : c.tertiary;

      final iconBg = iconColor.withValues(alpha: 0.1);

      final List<SubjectComponentData> components = items.map((item) {
        final fullName = item['name'] as String? ?? '';
        final isP = checkIsPractical(fullName);
        final creditsVal = double.tryParse(item['credits']?.toString() ?? '0')?.toInt() ?? 0;
        final grade = item['letter_grade'] as String? ?? '-';

        return SubjectComponentData(
          name: isP ? 'Practical' : 'Theory',
          credits: creditsVal,
          letterGrade: grade,
          points: getPointsForGrade(grade),
          code: item['code'] ?? '',
        );
      }).toList();

      components.sort((a, b) => a.name.contains('Theory') ? -1 : 1);

      final totalCredits = components.fold<int>(0, (sum, comp) => sum + comp.credits);

      cards.add(SubjectCardData(
        name: baseName,
        code: components.isNotEmpty ? components.first.code : '',
        icon: icon,
        iconColor: iconColor,
        iconBg: iconBg,
        totalCredits: totalCredits,
        components: components,
      ));
    }

    cards.sort((a, b) {
      final creditCompare = b.totalCredits.compareTo(a.totalCredits);
      if (creditCompare != 0) return creditCompare;
      return a.name.compareTo(b.name);
    });

    return cards;
  }

  int calculateCreditsEarned(List<Map<String, dynamic>> rawSubjects) {
    int total = 0;
    for (var sub in rawSubjects) {
      final grade = sub['letter_grade']?.toString().toUpperCase().trim();
      final credits = double.tryParse(sub['credits']?.toString() ?? '0')?.toInt() ?? 0;
      if (grade != null && grade.isNotEmpty && grade != 'F' && grade != '-') {
        total += credits;
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    if (_isLoadingSemesters) {
      return Scaffold(
        backgroundColor: c.surface,
        appBar: const StudentHubAppBar(title: 'StudentHub'),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_semesters.isEmpty) {
      return Scaffold(
        backgroundColor: c.surface,
        appBar: const StudentHubAppBar(title: 'StudentHub'),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.school_outlined, size: 64, color: c.outline),
              const SizedBox(height: 16),
              Text(
                'No Semesters Found',
                style: AppTextStyles.headlineMd(color: c.onSurface),
              ),
              const SizedBox(height: 8),
              Text(
                'Please configure your student profile to synchronize records.',
                style: AppTextStyles.bodyMd(color: c.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }

    final double semesterGpa = double.tryParse(_selectedSemester?['gpa']?.toString() ?? '0') ?? 0.0;
    final int creditsEarned = calculateCreditsEarned(_subjects);

    final String rankText = semesterGpa > 0.0 
        ? '$creditsEarned Credits Earned'
        : 'Pending  ·  $creditsEarned Cr';

    return Scaffold(
      backgroundColor: c.surface,
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: c.primary,
        backgroundColor: c.surfaceContainerLowest,
        strokeWidth: 2.5,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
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
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
              // GPA Ring Card
              GpaRingCard(
                key: ValueKey(_selectedSemester?['id']),
                isActive: widget.isActive,
                gpa: semesterGpa,
                rank: rankText,
              ),
              const SizedBox(height: 16),

              // Chronological Semester Dropdown Selector
              Align(
                alignment: Alignment.centerRight,
                child: Theme(
                  data: Theme.of(context).copyWith(
                    hoverColor: Colors.transparent,
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                  ),
                  child: PopupMenuButton<Map<String, dynamic>>(
                    offset: const Offset(0, 40),
                    elevation: 4,
                    color: c.surfaceContainerLow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: c.outlineVariant.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    onSelected: (Map<String, dynamic> sem) {
                      setState(() {
                        _selectedSemester = sem;
                        _isLoadingSubjects = true;
                      });
                      // Allow auto-sync so completed semesters with missing grades get scraped on switch
                      _loadSubjectsData(sem, autoSyncIfEmpty: true);
                    },
                    itemBuilder: (BuildContext context) {
                      return _semesters.map((Map<String, dynamic> sem) {
                        final isSelected = sem['id'] == _selectedSemester?['id'];
                        final label = sem['label'] ?? 'Semester ${sem['number']}';
                        return PopupMenuItem<Map<String, dynamic>>(
                          value: sem,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                label,
                                style: AppTextStyles.bodyLg(
                                  color: isSelected ? c.primary : c.onSurface,
                                ).copyWith(
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                ),
                              ),
                              if (isSelected) ...[
                                const SizedBox(width: 24),
                                Icon(
                                  Icons.check_rounded,
                                  color: c.primary,
                                  size: 18,
                                ),
                              ],
                            ],
                          ),
                        );
                      }).toList();
                    },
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
                            _selectedSemester?['label'] ?? 'Semester ${_selectedSemester?['number']}',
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
                ),
              ),
              const SizedBox(height: 16),

              // Section header row with subjects count badge
              Row(
                children: [
                  Text(
                    'Subject Breakdown',
                    style: AppTextStyles.headlineMd(color: c.onSurface),
                  ),
                  const Spacer(),
                  if (!_isLoadingSubjects)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: c.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_consolidatedSubjects.length} subjects',
                        style: AppTextStyles.labelLg(color: c.primary),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),

              AnimatedSwitcher(
                duration: const Duration(milliseconds: 340),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.04),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: _isLoadingSubjects
                    ? const _PulsingSkeletonList(key: ValueKey('skeletons'))
                    : Column(
                        key: ValueKey(_selectedSemester?['id']),
                        children: _consolidatedSubjects.isEmpty
                            ? [
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 40),
                                  child: Center(
                                    child: Column(
                                      children: [
                                        Icon(Icons.cloud_sync_rounded, size: 48, color: c.outlineVariant),
                                        const SizedBox(height: 12),
                                        Text(
                                          'No synced subjects',
                                          style: AppTextStyles.bodyLg(color: c.onSurfaceVariant)
                                              .copyWith(fontWeight: FontWeight.w600),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Pull down to refresh or wait for auto-sync.',
                                          style: AppTextStyles.labelLg(color: c.onSurfaceVariant),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              ]
                            : List.generate(_consolidatedSubjects.length, (i) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: SubjectAccordion(
                                    data: _consolidatedSubjects[i],
                                    initiallyExpanded: false,
                                  ),
                                );
                              }),
                      ),
              ),  // closes AnimatedSwitcher
                ]),  // closes SliverChildListDelegate
              ),  // closes SliverList
            ),  // closes SliverPadding
          ],  // closes slivers
        ),  // closes CustomScrollView
      ),  // closes RefreshIndicator
    );
  }
}

class _PulsingSkeletonList extends StatefulWidget {
  const _PulsingSkeletonList({super.key});

  @override
  State<_PulsingSkeletonList> createState() => _PulsingSkeletonListState();
}

class _PulsingSkeletonListState extends State<_PulsingSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseCtrl,
      builder: (context, child) {
        return Opacity(
          opacity: 0.45 + (_pulseCtrl.value * 0.45),
          child: child,
        );
      },
      child: Column(
        children: List.generate(3, (i) => _buildSkeletonCard(context)),
      ),
    );
  }

  Widget _buildSkeletonCard(BuildContext context) {
    final c = context.colors;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: c.outlineVariant.withValues(alpha: 0.25),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 140,
                  height: 16,
                  decoration: BoxDecoration(
                    color: c.outlineVariant.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 80,
                  height: 12,
                  decoration: BoxDecoration(
                    color: c.outlineVariant.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 40,
            height: 24,
            decoration: BoxDecoration(
              color: c.outlineVariant.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ],
      ),
    );
  }
}
