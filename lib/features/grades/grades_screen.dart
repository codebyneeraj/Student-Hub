import 'package:flutter/material.dart';
import '../../core/widgets/top_app_bar.dart';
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
  String _selectedSemester = 'Semester 5';

  final List<String> _semesters = [
    'Semester 5',
    'Semester 4',
    'Semester 3',
    'Semester 2',
    'Semester 1',
  ];

  Map<String, _SemesterInfo> _getSemesterData(ColorScheme c) {
    return {
      'Semester 5': _SemesterInfo(
        gpa: 8.5,
        rank: 'Top 5% of class',
        subjects: [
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
        ],
      ),
      'Semester 4': _SemesterInfo(
        gpa: 8.9,
        rank: 'Top 3% of class',
        subjects: [
          SubjectData(
            icon: Icons.settings_input_component_rounded,
            iconColor: c.primary,
            iconBg: c.primary.withValues(alpha: 0.1),
            name: 'Computer Networks',
            code: 'CS303 \u2022 Prof. Davis',
            totalScore: 90,
            maxTotal: 100,
            breakdown: [
              SubjectScore(label: 'Sessional Exams', score: 27, maxScore: 30),
              SubjectScore(label: 'Practical & Lab', score: 19, maxScore: 20),
              SubjectScore(label: 'Final Examination', score: 44, maxScore: 50),
            ],
          ),
          SubjectData(
            icon: Icons.code_rounded,
            iconColor: c.secondary,
            iconBg: c.secondary.withValues(alpha: 0.1),
            name: 'Software Engineering',
            code: 'CS305 \u2022 Dr. Clark',
            totalScore: 88,
            maxTotal: 100,
            breakdown: [
              SubjectScore(label: 'Sessional Exams', score: 26, maxScore: 30),
              SubjectScore(label: 'Practical & Lab', score: 18, maxScore: 20),
              SubjectScore(label: 'Final Examination', score: 44, maxScore: 50),
            ],
          ),
          SubjectData(
            icon: Icons.analytics_rounded,
            iconColor: c.tertiary,
            iconBg: c.tertiary.withValues(alpha: 0.1),
            name: 'Theory of Computation',
            code: 'CS306 \u2022 Prof. Evans',
            totalScore: 85,
            maxTotal: 100,
            breakdown: [
              SubjectScore(label: 'Sessional Exams', score: 24, maxScore: 30),
              SubjectScore(label: 'Practical & Lab', score: 18, maxScore: 20),
              SubjectScore(label: 'Final Examination', score: 43, maxScore: 50),
            ],
          ),
        ],
      ),
      'Semester 3': _SemesterInfo(
        gpa: 8.2,
        rank: 'Top 8% of class',
        subjects: [
          SubjectData(
            icon: Icons.schema_rounded,
            iconColor: c.primary,
            iconBg: c.primary.withValues(alpha: 0.1),
            name: 'Data Structures',
            code: 'CS201 \u2022 Dr. Lee',
            totalScore: 83,
            maxTotal: 100,
            breakdown: [
              SubjectScore(label: 'Sessional Exams', score: 25, maxScore: 30),
              SubjectScore(label: 'Practical & Lab', score: 18, maxScore: 20),
              SubjectScore(label: 'Final Examination', score: 40, maxScore: 50),
            ],
          ),
          SubjectData(
            icon: Icons.functions_rounded,
            iconColor: c.secondary,
            iconBg: c.secondary.withValues(alpha: 0.1),
            name: 'Discrete Mathematics',
            code: 'CS202 \u2022 Prof. Green',
            totalScore: 80,
            maxTotal: 100,
            breakdown: [
              SubjectScore(label: 'Sessional Exams', score: 23, maxScore: 30),
              SubjectScore(label: 'Final Examination', score: 57, maxScore: 70),
            ],
          ),
          SubjectData(
            icon: Icons.layers_rounded,
            iconColor: c.tertiary,
            iconBg: c.tertiary.withValues(alpha: 0.1),
            name: 'OOP in C++',
            code: 'CS203 \u2022 Dr. Adams',
            totalScore: 89,
            maxTotal: 100,
            breakdown: [
              SubjectScore(label: 'Sessional Exams', score: 26, maxScore: 30),
              SubjectScore(label: 'Practical & Lab', score: 19, maxScore: 20),
              SubjectScore(label: 'Final Examination', score: 44, maxScore: 50),
            ],
          ),
        ],
      ),
      'Semester 2': _SemesterInfo(
        gpa: 7.8,
        rank: 'Top 15% of class',
        subjects: [
          SubjectData(
            icon: Icons.memory_rounded,
            iconColor: c.primary,
            iconBg: c.primary.withValues(alpha: 0.1),
            name: 'Digital Electronics',
            code: 'EC102 \u2022 Prof. Hall',
            totalScore: 76,
            maxTotal: 100,
            breakdown: [
              SubjectScore(label: 'Sessional Exams', score: 22, maxScore: 30),
              SubjectScore(label: 'Practical & Lab', score: 16, maxScore: 20),
              SubjectScore(label: 'Final Examination', score: 38, maxScore: 50),
            ],
          ),
          SubjectData(
            icon: Icons.show_chart_rounded,
            iconColor: c.secondary,
            iconBg: c.secondary.withValues(alpha: 0.1),
            name: 'Calculus II',
            code: 'MA102 \u2022 Dr. Bell',
            totalScore: 81,
            maxTotal: 100,
            breakdown: [
              SubjectScore(label: 'Sessional Exams', score: 24, maxScore: 30),
              SubjectScore(label: 'Final Examination', score: 57, maxScore: 70),
            ],
          ),
          SubjectData(
            icon: Icons.developer_board_rounded,
            iconColor: c.tertiary,
            iconBg: c.tertiary.withValues(alpha: 0.1),
            name: 'Computer Organization',
            code: 'CS102 \u2022 Prof. Wright',
            totalScore: 78,
            maxTotal: 100,
            breakdown: [
              SubjectScore(label: 'Sessional Exams', score: 22, maxScore: 30),
              SubjectScore(label: 'Practical & Lab', score: 17, maxScore: 20),
              SubjectScore(label: 'Final Examination', score: 39, maxScore: 50),
            ],
          ),
        ],
      ),
      'Semester 1': _SemesterInfo(
        gpa: 8.0,
        rank: 'Top 12% of class',
        subjects: [
          SubjectData(
            icon: Icons.timeline_rounded,
            iconColor: c.primary,
            iconBg: c.primary.withValues(alpha: 0.1),
            name: 'Calculus I',
            code: 'MA101 \u2022 Dr. Bell',
            totalScore: 85,
            maxTotal: 100,
            breakdown: [
              SubjectScore(label: 'Sessional Exams', score: 25, maxScore: 30),
              SubjectScore(label: 'Final Examination', score: 60, maxScore: 70),
            ],
          ),
          SubjectData(
            icon: Icons.data_object_rounded,
            iconColor: c.secondary,
            iconBg: c.secondary.withValues(alpha: 0.1),
            name: 'Intro to Programming',
            code: 'CS101 \u2022 Dr. Patel',
            totalScore: 90,
            maxTotal: 100,
            breakdown: [
              SubjectScore(label: 'Sessional Exams', score: 27, maxScore: 30),
              SubjectScore(label: 'Practical & Lab', score: 19, maxScore: 20),
              SubjectScore(label: 'Final Examination', score: 44, maxScore: 50),
            ],
          ),
          SubjectData(
            icon: Icons.science_rounded,
            iconColor: c.tertiary,
            iconBg: c.tertiary.withValues(alpha: 0.1),
            name: 'Engineering Physics',
            code: 'PH101 \u2022 Prof. Carter',
            totalScore: 74,
            maxTotal: 100,
            breakdown: [
              SubjectScore(label: 'Sessional Exams', score: 21, maxScore: 30),
              SubjectScore(label: 'Practical & Lab', score: 15, maxScore: 20),
              SubjectScore(label: 'Final Examination', score: 38, maxScore: 50),
            ],
          ),
        ],
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final semDataMap = _getSemesterData(c);
    final currentSemData = semDataMap[_selectedSemester] ?? semDataMap['Semester 5']!;

    return Scaffold(
      backgroundColor: c.surface,
      appBar: const StudentHubAppBar(title: 'StudentHub'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // GPA Ring — keyed so it replays animation on semester change
            GpaRingCard(
              key: ValueKey(_selectedSemester),
              isActive: widget.isActive,
              gpa: currentSemData.gpa,
              rank: currentSemData.rank,
            ),
            const SizedBox(height: 16),
            // Semester Dropdown
            Align(
              alignment: Alignment.centerRight,
              child: Theme(
                data: Theme.of(context).copyWith(
                  hoverColor: Colors.transparent,
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                ),
                child: PopupMenuButton<String>(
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
                  onSelected: (String value) {
                    setState(() {
                      _selectedSemester = value;
                    });
                  },
                  itemBuilder: (BuildContext context) {
                    return _semesters.map((String sem) {
                      final isSelected = sem == _selectedSemester;
                      return PopupMenuItem<String>(
                        value: sem,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              sem,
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
                          _selectedSemester,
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
            // Section header row with subject count badge
            Row(
              children: [
                Text(
                  'Subject Breakdown',
                  style: AppTextStyles.headlineMd(color: c.onSurface),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: c.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${currentSemData.subjects.length} subjects',
                    style: AppTextStyles.labelLg(color: c.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Animated list — cross-fades when semester changes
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
              child: Column(
                key: ValueKey(_selectedSemester),
                children: List.generate(currentSemData.subjects.length, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SubjectAccordion(
                      data: currentSemData.subjects[i],
                      initiallyExpanded: false,
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SemesterInfo {
  final double gpa;
  final String rank;
  final List<SubjectData> subjects;

  _SemesterInfo({
    required this.gpa,
    required this.rank,
    required this.subjects,
  });
}
