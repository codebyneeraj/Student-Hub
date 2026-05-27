import 'package:flutter/material.dart';

/// A widget that renders the official 4-colored Google "G" logo vector paths.
/// Scales dynamically to fit the given [size].
class GoogleSvgIcon extends StatelessWidget {
  final double size;

  const GoogleSvgIcon({
    super.key,
    this.size = 24.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(
        painter: _GoogleIconPainter(),
      ),
    );
  }
}

/// A widget that renders the official high-fidelity Apple logo vector path.
/// Scales dynamically to fit the given [size] and tints with the given [color].
class AppleSvgIcon extends StatelessWidget {
  final double size;
  final Color? color;

  const AppleSvgIcon({
    super.key,
    this.size = 24.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? IconTheme.of(context).color ?? Colors.black;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _AppleIconPainter(color: effectiveColor),
      ),
    );
  }
}

/// A widget that renders the premium StudentHub brand logo.
/// Combines a modern graduation mortarboard cap with a stylized open academic book.
/// Scales dynamically to fit the given [size] and tints with the given [color].
class AppLogoSvgIcon extends StatelessWidget {
  final double size;
  final Color? color;

  const AppLogoSvgIcon({
    super.key,
    this.size = 24.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _AppLogoIconPainter(color: effectiveColor),
      ),
    );
  }
}

class _GoogleIconPainter extends CustomPainter {
  const _GoogleIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    // Scale the canvas to a standard 24x24 viewport
    canvas.scale(size.width / 24.0, size.height / 24.0);

    final fillPaint = Paint()..style = PaintingStyle.fill;

    // 1. Blue right arch & horizontal bar (#4285F4)
    final bluePath = Path()
      ..moveTo(22.56, 12.25)
      ..cubicTo(22.56, 11.47, 22.49, 10.72, 22.36, 10.0)
      ..lineTo(12.0, 10.0)
      ..lineTo(12.0, 14.26)
      ..lineTo(17.92, 14.26)
      ..cubicTo(17.66, 15.63, 16.88, 16.79, 15.71, 17.57)
      ..lineTo(15.71, 20.34)
      ..lineTo(19.28, 20.34)
      ..cubicTo(21.37, 18.25, 22.56, 15.5, 22.56, 12.25)
      ..close();
    fillPaint.color = const Color(0xFF4285F4);
    canvas.drawPath(bluePath, fillPaint);

    // 2. Green bottom arch (#34A853)
    final greenPath = Path()
      ..moveTo(12.0, 23.0)
      ..cubicTo(14.97, 23.0, 17.46, 22.02, 19.28, 20.34)
      ..lineTo(15.71, 17.57)
      ..cubicTo(14.73, 18.23, 13.48, 18.63, 12.0, 18.63)
      ..cubicTo(9.14, 18.63, 6.71, 16.7, 5.84, 14.1)
      ..lineTo(2.18, 14.1)
      ..lineTo(2.18, 16.94)
      ..cubicTo(3.99, 20.53, 7.7, 23.0, 12.0, 23.0)
      ..close();
    fillPaint.color = const Color(0xFF34A853);
    canvas.drawPath(greenPath, fillPaint);

    // 3. Yellow left arch (#FBBC05)
    final yellowPath = Path()
      ..moveTo(5.84, 14.1)
      ..cubicTo(5.62, 13.44, 5.49, 12.74, 5.49, 12.0)
      ..cubicTo(5.49, 11.26, 5.62, 10.56, 5.84, 9.9)
      ..lineTo(5.84, 7.06)
      ..lineTo(2.18, 7.06)
      ..cubicTo(1.43, 8.55, 1.0, 10.22, 1.0, 12.0)
      ..cubicTo(1.0, 13.78, 1.43, 15.45, 2.18, 16.94)
      ..lineTo(5.84, 14.1)
      ..close();
    fillPaint.color = const Color(0xFFFBBC05);
    canvas.drawPath(yellowPath, fillPaint);

    // 4. Red top arch (#EA4335)
    final redPath = Path()
      ..moveTo(12.0, 5.38)
      ..cubicTo(13.62, 5.38, 15.06, 5.94, 16.21, 7.02)
      ..lineTo(19.36, 3.87)
      ..cubicTo(17.45, 2.09, 14.97, 1.0, 12.0, 1.0)
      ..cubicTo(7.7, 1.0, 3.99, 3.47, 2.18, 7.06)
      ..lineTo(5.84, 9.9)
      ..cubicTo(6.71, 7.3, 9.14, 5.37, 12.0, 5.38)
      ..close();
    fillPaint.color = const Color(0xFFEA4335);
    canvas.drawPath(redPath, fillPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AppleIconPainter extends CustomPainter {
  final Color color;

  _AppleIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    // Scale canvas to a standard 24x24 viewport
    canvas.scale(size.width / 24.0, size.height / 24.0);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(18.71, 19.5)
      ..cubicTo(17.88, 20.74, 17.0, 21.95, 15.66, 21.97)
      ..cubicTo(14.32, 22.0, 13.89, 21.18, 12.37, 21.18)
      ..cubicTo(10.84, 21.18, 10.37, 21.95, 9.1, 22.0)
      ..cubicTo(7.79, 22.05, 6.8, 20.68, 5.96, 19.47)
      ..cubicTo(4.25, 17.0, 2.94, 12.45, 4.7, 9.39)
      ..cubicTo(5.57, 7.87, 7.13, 6.91, 8.82, 6.88)
      ..cubicTo(10.1, 6.86, 11.32, 7.75, 12.11, 7.75)
      ..cubicTo(12.89, 7.75, 14.37, 6.68, 15.92, 6.84)
      ..cubicTo(16.57, 6.87, 18.39, 7.1, 19.56, 8.82)
      ..cubicTo(19.47, 8.88, 17.39, 10.1, 17.41, 12.63)
      ..cubicTo(17.44, 15.65, 20.06, 16.66, 20.1, 16.67)
      ..cubicTo(20.08, 16.74, 19.67, 18.11, 18.71, 19.5)
      ..moveTo(15.97, 4.17)
      ..cubicTo(16.63, 3.37, 17.07, 2.28, 16.95, 1.0)
      ..cubicTo(16.0, 1.04, 14.9, 1.6, 14.24, 2.38)
      ..cubicTo(13.68, 3.04, 13.19, 4.14, 13.34, 5.39)
      ..cubicTo(14.39, 5.47, 15.4, 4.88, 15.97, 4.17)
      ..close();

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AppleIconPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _AppLogoIconPainter extends CustomPainter {
  final Color color;

  _AppLogoIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    // Scale canvas to a standard 24x24 viewport
    canvas.scale(size.width / 24.0, size.height / 24.0);

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // 1. Mortarboard cap top (diamond shape)
    final topDiamond = Path()
      ..moveTo(12.0, 3.0)
      ..lineTo(22.0, 8.0)
      ..lineTo(12.0, 13.0)
      ..lineTo(2.0, 8.0)
      ..close();
    canvas.drawPath(topDiamond, fillPaint);

    // 2. Mortarboard cap base (under arch)
    final capBase = Path()
      ..moveTo(6.0, 10.5)
      ..lineTo(6.0, 14.0)
      ..cubicTo(6.0, 17.0, 18.0, 17.0, 18.0, 14.0)
      ..lineTo(18.0, 10.5)
      ..cubicTo(16.2, 11.8, 14.2, 12.5, 12.0, 12.5)
      ..cubicTo(9.8, 12.5, 7.8, 11.8, 6.0, 10.5)
      ..close();
    canvas.drawPath(capBase, fillPaint);

    // 3. Tassel
    final tassel = Path()
      ..moveTo(17.5, 8.5)
      ..lineTo(20.5, 11.0)
      ..lineTo(20.5, 15.5)
      ..cubicTo(20.5, 16.0, 20.0, 16.5, 19.5, 16.5)
      ..cubicTo(19.0, 16.5, 18.5, 16.0, 18.5, 15.5)
      ..lineTo(18.5, 12.0)
      ..close();
    canvas.drawPath(tassel, fillPaint);

    // 4. Stylized open academic book pages (emblem base)
    final bookLeft = Path()
      ..moveTo(12.0, 19.5)
      ..cubicTo(9.5, 17.8, 6.0, 17.8, 3.5, 18.5)
      ..lineTo(3.5, 14.5)
      ..cubicTo(6.0, 13.8, 9.5, 13.8, 12.0, 15.2)
      ..close();
    canvas.drawPath(bookLeft, fillPaint);

    final bookRight = Path()
      ..moveTo(12.0, 19.5)
      ..cubicTo(14.5, 17.8, 18.0, 17.8, 20.5, 18.5)
      ..lineTo(20.5, 14.5)
      ..cubicTo(18.0, 13.8, 14.5, 13.8, 12.0, 15.2)
      ..close();
    canvas.drawPath(bookRight, fillPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AppLogoIconPainter oldDelegate) =>
      oldDelegate.color != color;
}
