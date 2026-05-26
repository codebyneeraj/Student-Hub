import 'package:flutter/material.dart';
import '../../../theme/app_text_styles.dart';
import '../../../theme/theme_extensions.dart';

class SubjectScore {
  final String label;
  final int score;
  final int maxScore;
  SubjectScore({required this.label, required this.score, required this.maxScore});
  double get fraction => score / maxScore;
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
    with SingleTickerProviderStateMixin {
  late bool _expanded;
  late final AnimationController _ctrl;
  late final Animation<double> _expandAnim;
  late final Animation<double> _iconAnim;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      value: widget.initiallyExpanded ? 1.0 : 0.0,
    );
    _expandAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
    _iconAnim = Tween<double>(begin: 0, end: 0.5).animate(_expandAnim);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    _expanded ? _ctrl.forward() : _ctrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.outlineVariant.withValues(alpha: 0.5)),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        children: [
          // Header button
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: _toggle,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    // Icon
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: widget.data.iconBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(widget.data.icon,
                          color: widget.data.iconColor, size: 20),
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
                    Text(
                      '${widget.data.totalScore}/${widget.data.maxTotal}',
                      style: AppTextStyles.headlineMd(color: c.primary),
                    ),
                    const SizedBox(width: 8),
                    // Chevron
                    RotationTransition(
                      turns: _iconAnim,
                      child: Icon(Icons.expand_more_rounded,
                          color: c.onSurfaceVariant, size: 22),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Expandable content
          SizeTransition(
            sizeFactor: _expandAnim,
            child: Column(
              children: [
                Divider(
                  height: 1,
                  color: c.outlineVariant.withValues(alpha: 0.5),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                  child: Column(
                    children: widget.data.breakdown.map((s) {
                      return _ScoreRow(score: s);
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final SubjectScore score;
  const _ScoreRow({required this.score});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final extra = context.extraColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              score.label,
              style: AppTextStyles.bodyMd(color: c.onSurfaceVariant),
            ),
          ),
          Text(
            '${score.score} / ${score.maxScore}',
            style: AppTextStyles.bodyMd(color: c.onSurface)
                .copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 80,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: score.fraction,
                minHeight: 6,
                backgroundColor: extra.surfaceVariant,
                valueColor:
                    AlwaysStoppedAnimation<Color>(c.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
