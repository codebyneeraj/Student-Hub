import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../theme/app_text_styles.dart';
import '../../../theme/theme_extensions.dart';

class SubjectComponentData {
  final String name; // e.g. 'Theory Component' or 'Practical Component'
  final int credits;
  final String letterGrade;
  final int points;
  final String code;

  const SubjectComponentData({
    required this.name,
    required this.credits,
    required this.letterGrade,
    required this.points,
    required this.code,
  });
}

class SubjectCardData {
  final String name; // Base subject name e.g. 'Applied Chemistry'
  final String code; // e.g. 'ASC X01'
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final int totalCredits;
  final List<SubjectComponentData> components;

  const SubjectCardData({
    required this.name,
    required this.code,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.totalCredits,
    required this.components,
  });

  bool get isConsolidated => components.length > 1;

  String get letterGrade => components.isNotEmpty ? components.first.letterGrade : '-';
  int get points => components.isNotEmpty ? components.first.points : 0;
}

class SubjectAccordion extends StatefulWidget {
  final SubjectCardData data;
  final bool initiallyExpanded;

  const SubjectAccordion({
    super.key,
    required this.data,
    this.initiallyExpanded = false,
  });

  @override
  State<SubjectAccordion> createState() => _SubjectAccordionState();
}

class _SubjectAccordionState extends State<SubjectAccordion>
    with TickerProviderStateMixin {
  late bool _expanded;

  // Accordion open/close controllers
  late final AnimationController _expandCtrl;
  late final Animation<double> _expandAnim;
  late final Animation<double> _chevronAnim;

  // Staggered content fade-in controller (runs after open)
  late final AnimationController _contentCtrl;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;

    _expandCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      value: widget.initiallyExpanded ? 1.0 : 0.0,
    );
    _expandAnim = CurvedAnimation(
      parent: _expandCtrl,
      curve: Curves.easeInOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _chevronAnim = Tween<double>(begin: 0, end: 0.5).animate(
      CurvedAnimation(parent: _expandCtrl, curve: Curves.easeInOutCubic),
    );

    _contentCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
      value: widget.initiallyExpanded ? 1.0 : 0.0,
    );

    if (widget.initiallyExpanded && widget.data.isConsolidated) {
      _contentCtrl.forward();
    }
  }

  @override
  void dispose() {
    _expandCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  void _toggle() {
    if (!widget.data.isConsolidated) return;

    final expanding = !_expanded;
    setState(() => _expanded = expanding);

    if (expanding) {
      _expandCtrl.forward();
      // Start content animation slightly after expand begins
      Future.delayed(const Duration(milliseconds: 160), () {
        if (mounted && _expanded) _contentCtrl.forward(from: 0);
      });
      // Autoscroll after expansion is mostly done
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted && _expanded) {
          Scrollable.ensureVisible(
            context,
            duration: const Duration(milliseconds: 380),
            alignment: 0.1,
            curve: Curves.easeInOutCubic,
          );
        }
      });
    } else {
      _contentCtrl.reset();
      _expandCtrl.reverse();
    }
  }

  Color _gradeColor(BuildContext context, String grade) {
    final c = context.colors;
    final g = grade.toUpperCase().trim();
    if (g == '-' || g.isEmpty) return c.outline;               // Muted grey for unpublished grades
    if (g == 'O' || g == 'A+') return const Color(0xFF22C55E); // Premium emerald green
    if (g == 'A' || g == 'B+') return c.primary;              // Adaptive brand violet
    if (g == 'B' || g == 'C+') return const Color(0xFFF59E0B); // Amber
    if (g == 'C' || g == 'D') return const Color(0xFFEF4444);  // Orange-red
    return c.error;                                            // Red/Muted
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isConsolidated = widget.data.isConsolidated;

    // Outer card container
    Widget cardContent = Container(
      decoration: BoxDecoration(
        color: c.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _expanded && isConsolidated
              ? c.primary.withValues(alpha: 0.35)
              : c.outlineVariant.withValues(alpha: 0.5),
          width: _expanded && isConsolidated ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        children: [
          // ─── Card Header ───
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                // Animated icon bg that brightens when expanded
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _expanded && isConsolidated
                        ? widget.data.iconColor.withValues(alpha: 0.18)
                        : widget.data.iconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    widget.data.icon,
                    color: widget.data.iconColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                // Subject Name, Code & Credits
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.data.name,
                        style: AppTextStyles.bodyLg(color: c.onSurface)
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${widget.data.code}  ·  ${widget.data.totalCredits} Cr',
                        style: AppTextStyles.labelLg(color: c.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Right Side Actions (Grade display vs Chevron dropdown toggle)
                if (isConsolidated) ...[
                  // Chevron toggle button (Consolidated)
                  RotationTransition(
                    turns: _chevronAnim,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: _expanded
                            ? c.primary.withValues(alpha: 0.08)
                            : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.expand_more_rounded,
                        color: _expanded ? c.primary : c.onSurfaceVariant,
                        size: 22,
                      ),
                    ),
                  ),
                ] else ...[
                  // Grade & Pointer details directly in header (Single Component)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.data.letterGrade == '-' || widget.data.letterGrade.isEmpty
                            ? '—'
                            : widget.data.letterGrade,
                        style: AppTextStyles.headlineMd(
                          color: _gradeColor(context, widget.data.letterGrade),
                        ).copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        widget.data.letterGrade == '-' || widget.data.letterGrade.isEmpty
                            ? 'Pending'
                            : '${widget.data.points} Pnt',
                        style: AppTextStyles.labelLg(color: c.onSurfaceVariant),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // ─── Expandable Dropdown (Consolidated Theory/Practical only) ───
          if (isConsolidated)
            SizeTransition(
              sizeFactor: _expandAnim,
              alignment: Alignment.topCenter,
              child: Column(
                children: [
                  // Thin decorative gradient separator
                  Container(
                    height: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          c.primary.withValues(alpha: 0.25),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                    child: Column(
                      children: List.generate(
                        widget.data.components.length,
                        (i) {
                          final comp = widget.data.components[i];
                          // Stagger animation delay: each row fades in 60ms after the previous
                          final rowDelay = i * 60.0 / 1000.0;
                          final rowAnim = CurvedAnimation(
                            parent: _contentCtrl,
                            curve: Interval(
                              rowDelay,
                              math.min(1.0, rowDelay + 0.6),
                              curve: Curves.easeOutCubic,
                            ),
                          );

                          return FadeTransition(
                            opacity: rowAnim,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.15),
                                end: Offset.zero,
                              ).animate(rowAnim),
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  children: [
                                    // Component label & credits
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            comp.name,
                                            style: AppTextStyles.bodyMd(
                                                    color: c.onSurface)
                                                .copyWith(
                                                    fontWeight: FontWeight.w600),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${comp.code}  ·  ${comp.credits} Cr',
                                            style: AppTextStyles.labelLg(
                                                color: c.onSurfaceVariant),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Component Grade & Points
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          comp.letterGrade == '-' || comp.letterGrade.isEmpty
                                              ? '—'
                                              : comp.letterGrade,
                                          style: AppTextStyles.bodyLg(
                                            color: _gradeColor(
                                                context, comp.letterGrade),
                                          ).copyWith(fontWeight: FontWeight.w800),
                                        ),
                                        const SizedBox(height: 1),
                                        Text(
                                          comp.letterGrade == '-' || comp.letterGrade.isEmpty
                                              ? 'Pending'
                                              : '${comp.points} Pnt',
                                          style: AppTextStyles.labelLg(
                                              color: c.onSurfaceVariant),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );

    // Apply InkWell interactive wrapper only if consolidated/expandable
    if (isConsolidated) {
      return Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _toggle,
          splashColor: c.primary.withValues(alpha: 0.06),
          highlightColor: c.primary.withValues(alpha: 0.04),
          child: cardContent,
        ),
      );
    }

    return cardContent;
  }
}
