import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';

/// The Google + Apple social login buttons row shown at the bottom of
/// both login and signup form cards.
class SocialLoginRow extends StatelessWidget {
  const SocialLoginRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SocialButton(
            label: 'Google',
            icon: _GoogleIcon(),
            onTap: () {
              // TODO: Implement Google sign-in
            },
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _SocialButton(
            label: 'Apple',
            icon: const Icon(
              Icons.apple,
              size: 20,
              color: AppColors.onSurface,
            ),
            onTap: () {
              // TODO: Implement Apple sign-in
            },
          ),
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String label;
  final Widget icon;
  final VoidCallback onTap;

  const _SocialButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        splashColor: AppColors.primary.withValues(alpha: 0.08),
        highlightColor: AppColors.primary.withValues(alpha: 0.04),
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.outlineVariant,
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
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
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
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / 24.0;
    final paint = Paint()..style = PaintingStyle.fill;

    // 1. Red (top arc)
    final redPath = Path()
      ..moveTo(12.0 * s, 4.75 * s)
      ..cubicTo(13.77 * s, 4.75 * s, 15.35 * s, 5.36 * s, 16.6 * s, 6.55 * s)
      ..lineTo(20.06 * s, 3.09 * s)
      ..cubicTo(17.95 * s, 1.14 * s, 15.22 * s, 0.0 * s, 12.0 * s, 0.0 * s)
      ..cubicTo(7.38 * s, 0.0 * s, 3.41 * s, 2.65 * s, 1.45 * s, 6.51 * s)
      ..lineTo(5.51 * s, 9.66 * s)
      ..cubicTo(6.48 * s, 6.84 * s, 9.1 * s, 4.75 * s, 12.0 * s, 4.75 * s)
      ..close();
    paint.color = const Color(0xFFEA4335);
    canvas.drawPath(redPath, paint);

    // 2. Green (bottom arc)
    final greenPath = Path()
      ..moveTo(12.0 * s, 24.0 * s)
      ..cubicTo(16.66 * s, 24.0 * s, 20.57 * s, 22.46 * s, 23.41 * s, 19.82 * s)
      ..lineTo(19.46 * s, 16.76 * s)
      ..cubicTo(18.4 * s, 17.47 * s, 16.99 * s, 17.9 * s, 12.0 * s, 17.9 * s)
      ..cubicTo(9.1 * s, 17.9 * s, 6.48 * s, 15.81 * s, 5.51 * s, 12.99 * s)
      ..lineTo(1.42 * s, 16.15 * s)
      ..cubicTo(3.38 * s, 20.09 * s, 7.37 * s, 24.0 * s, 12.0 * s, 24.0 * s)
      ..close();
    paint.color = const Color(0xFF34A853);
    canvas.drawPath(greenPath, paint);

    // 3. Blue (right arc + horizontal bar)
    final bluePath = Path()
      ..moveTo(24.0 * s, 12.27 * s)
      ..cubicTo(24.0 * s, 11.41 * s, 23.92 * s, 10.63 * s, 23.77 * s, 9.86 * s)
      ..lineTo(12.0 * s, 9.86 * s)
      ..lineTo(12.0 * s, 14.54 * s)
      ..lineTo(18.73 * s, 14.54 * s)
      ..cubicTo(18.44 * s, 16.09 * s, 17.57 * s, 17.4 * s, 16.25 * s, 18.28 * s)
      ..lineTo(20.2 * s, 21.34 * s)
      ..cubicTo(22.51 * s, 19.21 * s, 24.0 * s, 16.03 * s, 24.0 * s, 12.27 * s)
      ..close();
    paint.color = const Color(0xFF4285F4);
    canvas.drawPath(bluePath, paint);

    // 4. Yellow (left arc)
    final yellowPath = Path()
      ..moveTo(5.51 * s, 12.99 * s)
      ..cubicTo(5.26 * s, 12.24 * s, 5.12 * s, 11.44 * s, 5.12 * s, 10.62 * s)
      ..cubicTo(5.12 * s, 9.8 * s, 5.26 * s, 9.0 * s, 5.51 * s, 8.25 * s)
      ..lineTo(1.45 * s, 5.09 * s)
      ..cubicTo(0.52 * s, 6.94 * s, 0.0 * s, 9.02 * s, 0.0 * s, 11.22 * s)
      ..cubicTo(0.0 * s, 13.42 * s, 0.52 * s, 15.5 * s, 1.45 * s, 17.35 * s)
      ..lineTo(5.51 * s, 12.99 * s)
      ..close();
    paint.color = const Color(0xFFFBBC05);
    canvas.drawPath(yellowPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
