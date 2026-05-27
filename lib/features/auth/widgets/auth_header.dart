import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/widgets/app_svg_icons.dart';
import '../../../theme/theme_extensions.dart';

final _poppinsTitle = GoogleFonts.poppins(
  fontSize: 30,
  fontWeight: FontWeight.w700,
  fontStyle: FontStyle.italic,
);

/// The top branding section shared by login and signup screens.
///
/// On the login screen: shows a cursive "StudentHub" logo with a school icon badge.
/// On the signup screen: shows a clean sans-serif "Join StudentHub" logo.
class AuthHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String description;
  final bool useCursiveTitle;

  const AuthHeader({
    super.key,
    required this.title,
    this.subtitle,
    required this.description,
    this.useCursiveTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final extra = context.extraColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        children: [
          // Icon badge (Only shown if cursive title style is active, e.g. login screen)
          if (useCursiveTitle) ...[
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: extra.primaryFixed,
                boxShadow: [
                  BoxShadow(
                    color: c.primary.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: AppLogoSvgIcon(
                  size: 32,
                  color: c.primary,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Title
          Text(
            title,
            style: useCursiveTitle
                ? _poppinsTitle.copyWith(color: c.primary)
                : TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: c.onSurface,
                  ),
          ),

          // Subtitle (login "Welcome back!")
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: c.onSurface,
              ),
            ),
          ],

          const SizedBox(height: 6),

          // Description
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.5,
              color: c.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
