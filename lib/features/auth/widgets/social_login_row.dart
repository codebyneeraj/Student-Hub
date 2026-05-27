import 'package:flutter/material.dart';
import '../../../core/widgets/app_svg_icons.dart';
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
            icon: const GoogleSvgIcon(size: 22),
            label: 'Google',
            onTap: () {},
          ),
        ),
        const SizedBox(width: 12),
        // Apple button
        Expanded(
          child: _SocialButton(
            icon: AppleSvgIcon(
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
