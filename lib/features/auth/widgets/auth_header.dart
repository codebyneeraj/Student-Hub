import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';

/// The top branding section shared by login and signup screens.
///
/// On the login screen: shows a cursive "Student Hub" title, a welcome subtitle,
/// and a short description — no icon.
///
/// On the signup screen: shows a graduation-cap icon in a circular badge,
/// a bold "Create Account" title, and a two-line description.
class AuthHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String description;
  final bool showLogo;
  final bool useCursiveTitle;

  const AuthHeader({
    super.key,
    required this.title,
    this.subtitle,
    required this.description,
    this.showLogo = false,
    this.useCursiveTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
      child: Column(
        children: [
          // Graduation cap icon badge (signup only)
          if (showLogo) ...[
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [
                    AppColors.primaryContainer,
                    AppColors.primary,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.school_rounded,
                color: AppColors.onPrimary,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Title
          Text(
            title,
            style: useCursiveTitle
                ? GoogleFonts.poppins(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    fontStyle: FontStyle.italic,
                    color: AppColors.primary,
                  )
                : GoogleFonts.inter(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onSurface,
                  ),
          ),

          // Subtitle (login "Welcome back!")
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
          ],

          const SizedBox(height: 6),

          // Description
          Text(
            description,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.5,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
