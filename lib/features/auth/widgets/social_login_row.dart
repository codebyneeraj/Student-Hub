import 'package:flutter/material.dart';
import '../../../theme/theme_extensions.dart';

/// The Google + Apple social login buttons row shown at the bottom of
/// both login and signup form cards.
class SocialLoginRow extends StatelessWidget {
  const SocialLoginRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Google button
        Expanded(
          child: _SocialButton(
            icon: _GoogleIcon(),
            label: 'Google',
            onTap: () {},
          ),
        ),
        const SizedBox(width: 12),
        // Apple button
        Expanded(
          child: _SocialButton(
            icon: Icon(
              Icons.apple_rounded,
              size: 22,
              color: context.isDark ? Colors.white : Colors.black,
            ),
            label: 'Apple',
            onTap: () {},
          ),
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  final Widget icon;
  final String label;
  final VoidCallback onTap;

  const _SocialButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16),
      borderOnForeground: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: c.outlineVariant.withValues(alpha: 0.7),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: c.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A simplified coloured Google "G" icon built with Canvas.
class _GoogleIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: 20,
      child: CustomPaint(
        painter: _GoogleIconPainter(),
      ),
    );
  }
}

class _GoogleIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double r = w / 2;

    final center = Offset(r, r);
    final rect = Rect.fromCircle(center: center, radius: r);

    // 1. Red (Top)
    final redPaint = Paint()
      ..color = const Color(0xFFEA4335)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.square;
    canvas.drawArc(rect, -2.4, 1.8, false, redPaint);

    // 2. Yellow (Left)
    final yellowPaint = Paint()
      ..color = const Color(0xFFFBBC05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.square;
    canvas.drawArc(rect, -3.8, 1.4, false, yellowPaint);

    // 3. Green (Bottom)
    final greenPaint = Paint()
      ..color = const Color(0xFF34A853)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.square;
    canvas.drawArc(rect, 0.7, 1.8, false, greenPaint);

    // 4. Blue (Right)
    final bluePaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.square;
    canvas.drawArc(rect, -0.6, 1.4, false, bluePaint);

    // Horizontal bar of the G
    final blueBarPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.square;

    canvas.drawLine(
      Offset(r, r),
      Offset(w - 1.2, r),
      blueBarPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
