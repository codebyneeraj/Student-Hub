import 'package:flutter/material.dart';
import '../../theme/theme_extensions.dart';

class BentoCard extends StatefulWidget {
  final Widget child;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final List<BoxShadow>? customShadow;
  final Border? border;
  final double? height;
  final VoidCallback? onTap;

  const BentoCard({
    super.key,
    required this.child,
    this.backgroundColor,
    this.padding = const EdgeInsets.all(24),
    this.borderRadius = 24,
    this.customShadow,
    this.border,
    this.height,
    this.onTap,
  });

  @override
  State<BentoCard> createState() => _BentoCardState();
}

class _BentoCardState extends State<BentoCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _elevationAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _elevationAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bool tappable = widget.onTap != null;
    return MouseRegion(
      cursor: tappable ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: tappable ? (_) => _controller.forward() : null,
      onExit: tappable ? (_) => _controller.reverse() : null,
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: tappable ? (_) => _controller.forward() : null,
        onTapUp: tappable ? (_) => _controller.reverse() : null,
        onTapCancel: tappable ? () => _controller.reverse() : null,
        child: AnimatedBuilder(
          animation: _elevationAnim,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, -4 * _elevationAnim.value),
              child: Container(
                height: widget.height,
                decoration: BoxDecoration(
                  color: widget.backgroundColor ?? c.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  border: widget.border ??
                      Border.all(
                        color: c.outlineVariant.withValues(alpha: 0.3),
                        width: 1,
                      ),
                  boxShadow: widget.customShadow ??
                      [
                        BoxShadow(
                          color: Colors.black.withValues(alpha:
                              0.04 + 0.04 * _elevationAnim.value),
                          blurRadius: 20 + 20 * _elevationAnim.value,
                          offset: Offset(0, 4 + 8 * _elevationAnim.value),
                        ),
                      ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  child: Padding(
                    padding: widget.padding ?? const EdgeInsets.all(24),
                    child: child,
                  ),
                ),
              ),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}
