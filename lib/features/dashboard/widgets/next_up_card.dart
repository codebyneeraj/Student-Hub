import 'package:flutter/material.dart';
import '../../../theme/app_text_styles.dart';
import '../../../theme/theme_extensions.dart';

class NextUpCard extends StatefulWidget {
  const NextUpCard({super.key});

  @override
  State<NextUpCard> createState() => _NextUpCardState();
}

class _NextUpCardState extends State<NextUpCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glowCtrl;
  late final Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _glowAnim = CurvedAnimation(parent: _glowCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // A secondary gradient stop that works in both themes
    final gradientEnd = context.isDark
        ? const Color(0xFF5A42B0)
        : const Color(0xFF755EE0);

    return MouseRegion(
      onEnter: (_) => _glowCtrl.forward(),
      onExit: (_) => _glowCtrl.reverse(),
      child: AnimatedBuilder(
        animation: _glowAnim,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, -4 * _glowAnim.value),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  c.primaryContainer,
                  gradientEnd,
                ],
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: c.primaryContainer.withValues(alpha: 
                      0.25 + 0.2 * _glowAnim.value),
                  blurRadius: 30 + 10 * _glowAnim.value,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: child,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NEXT UP',
                        style: AppTextStyles.labelLg(
                          color: c.onPrimaryContainer.withValues(alpha: 0.8),
                        ).copyWith(letterSpacing: 1.2),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Data Structures',
                        style: AppTextStyles.display(
                          color: c.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            color: c.onPrimaryContainer.withValues(alpha: 0.9),
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '10:00 AM \u2022 Room 214',
                            style: AppTextStyles.bodyMd(
                              color:
                                  c.onPrimaryContainer.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Countdown chip
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Text(
                    'IN 45M',
                    style: AppTextStyles.labelLg(
                      color: c.onPrimaryContainer,
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Progress bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Preparation Progress',
                  style: AppTextStyles.labelLg(
                    color: c.onPrimaryContainer,
                  ),
                ),
                Text(
                  '85%',
                  style: AppTextStyles.labelLg(
                    color: c.onPrimaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: 0.85,
                minHeight: 6,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
