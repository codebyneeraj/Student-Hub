import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_text_styles.dart';
import '../../../theme/theme_extensions.dart';
import '../../../core/widgets/bento_card.dart';

final _playfairWatermark = GoogleFonts.playfairDisplay(
  fontSize: 130,
  fontWeight: FontWeight.w700,
  height: 1,
);

final _playfairQuote = GoogleFonts.playfairDisplay(
  fontSize: 22,
  fontWeight: FontWeight.w700,
  fontStyle: FontStyle.italic,
  height: 1.25,
);

class MotivationCard extends StatelessWidget {
  const MotivationCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return BentoCard(
      height: 170,
      padding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          // Watermark quote icon
          Positioned(
            top: -24,
            left: -10,
            child: Text(
              '\u201c',
              style: _playfairWatermark.copyWith(
                color: c.primary.withValues(alpha: 0.06),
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
                  color: c.onSurfaceVariant,
                ).copyWith(letterSpacing: 1.2),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Text(
                  '\u201cThe secret of getting ahead is getting started.\u201d',
                  style: _playfairQuote.copyWith(
                    color: c.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 1,
                    color: c.outlineVariant,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Mark Twain',
                    style: AppTextStyles.bodyMd(
                      color: c.onSurfaceVariant,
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
