import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../theme/app_text_styles.dart';
import '../../../theme/theme_extensions.dart';

class SubjectScore {
  final String label;
  final int score;
  final int maxScore;
  SubjectScore({required this.label, required this.score, required this.maxScore});
  double get fraction => maxScore == 0 ? 0.0 : score / maxScore;
}

class SubjectData {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String name;
  final String code;
  final int totalScore;
  final int maxTotal;
  final List<SubjectScore> breakdown;

  SubjectData({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.name,
    required this.code,
    required this.totalScore,
    required this.maxTotal,
    required this.breakdown,
  });

  double get percentage => maxTotal == 0 ? 0.0 : totalScore / maxTotal;
}

class SubjectAccordion extends StatefulWidget {
  final SubjectData data;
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

  // Accordion open/close controller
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

    if (widget.initiallyExpanded) {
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

  Color _gradeColor(BuildContext context, double pct) {
    final c = context.colors;
    if (pct >= 0.9) return const Color(0xFF22C55E); // green
    if (pct >= 0.75) return c.primary;              // brand violet
    if (pct >= 0.6) return const Color(0xFFF59E0B); // amber
    return const Color(0xFFEF4444);                 // red
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final pct = widget.data.percentage;
    final gradeColor = _gradeColor(context, pct);

    return AnimatedBuilder(
      animation: _expandCtrl,
      builder: (context, child) {
        return Material(
          color: c.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _expanded
                    ? c.primary.withValues(alpha: 0.35)
                    : c.outlineVariant.withValues(alpha: 0.5),
                width: _expanded ? 1.5 : 1.0,
              ),
            ),
            child: Column(
              children: [
                // ─── Header ───
                InkWell(
                  onTap: _toggle,
                  splashColor: c.primary.withValues(alpha: 0.06),
                  highlightColor: c.primary.withValues(alpha: 0.04),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        // Animated icon bg that brightens when expanded
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: _expanded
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
                        // Name & code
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
                                widget.data.code,
                                style: AppTextStyles.labelLg(
                                    color: c.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        // Score
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '${widget.data.totalScore}',
                                style: AppTextStyles.headlineMd(
                                    color: gradeColor),
                              ),
                              TextSpan(
                                text: '/${widget.data.maxTotal}',
                                style: AppTextStyles.bodyMd(
                                        color: c.onSurfaceVariant)
                                    .copyWith(fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Chevron
                        RotationTransition(
                          turns: _chevronAnim,
                          child: Icon(
                            Icons.expand_more_rounded,
                            color: _expanded ? c.primary : c.onSurfaceVariant,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ─── Expandable content ───
                SizeTransition(
                  sizeFactor: _expandAnim,
                  alignment: Alignment.topCenter,
                  child: Column(
                    children: [
                      // Thin gradient separator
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
                        padding:
                            const EdgeInsets.fromLTRB(18, 16, 18, 18),
                        child: Column(
                          children: List.generate(
                            widget.data.breakdown.length,
                            (i) {
                              // Stagger: each row starts 60ms after previous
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
                                    begin: const Offset(0, 0.25),
                                    end: Offset.zero,
                                  ).animate(rowAnim),
                                  child: _ScoreRow(
                                    score: widget.data.breakdown[i],
                                    animationProgress: rowAnim,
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
          ),
        );
      },
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final SubjectScore score;
  final Animation<double> animationProgress;

  const _ScoreRow({required this.score, required this.animationProgress});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  score.label,
                  style: AppTextStyles.bodyMd(color: c.onSurface)
                      .copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              AnimatedBuilder(
                animation: animationProgress,
                builder: (_, __) {
                  final displayScore =
                      (score.score * animationProgress.value).round();
                  return Text(
                    '$displayScore / ${score.maxScore}',
                    style: AppTextStyles.bodyMd(color: c.onSurface)
                        .copyWith(fontWeight: FontWeight.w700),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          AnimatedBuilder(
            animation: animationProgress,
            builder: (_, __) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: score.fraction * animationProgress.value,
                  minHeight: 5,
                  backgroundColor:
                      c.outlineVariant.withValues(alpha: 0.3),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    score.fraction >= 0.85
                        ? const Color(0xFF22C55E)
                        : score.fraction >= 0.6
                            ? c.primary
                            : const Color(0xFFF59E0B),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
