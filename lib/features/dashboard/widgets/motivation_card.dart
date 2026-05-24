import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/app_text_styles.dart';
import '../../../core/widgets/bento_card.dart';

class MotivationCard extends StatelessWidget {
  const MotivationCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      backgroundColor: AppColors.surfaceContainerLow,
      height: 220,
      padding: const EdgeInsets.all(28),
      child: Stack(
        children: [
          // Watermark quote icon
          Positioned(
            top: -16,
            left: -12,
            child: Text(
              '\u201c',
              style: GoogleFonts.playfairDisplay(
                fontSize: 160,
                fontWeight: FontWeight.w700,
                color: AppColors.primary.withValues(alpha: 0.06),
                height: 1,
              ),
            ),
          ),
          // Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DAILY MOTIVATION',
                style: AppTextStyles.labelLg(
                  color: AppColors.onSurfaceVariant,
                ).copyWith(letterSpacing: 1.2),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: Text(
                  '\u201cThe secret of getting ahead is getting started.\u201d',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    fontStyle: FontStyle.italic,
                    color: AppColors.onSurface,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 1,
                    color: AppColors.outlineVariant,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Mark Twain',
                    style: AppTextStyles.bodyMd(
                      color: AppColors.onSurfaceVariant,
                    ).copyWith(fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
