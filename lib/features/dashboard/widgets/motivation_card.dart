import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/theme_extensions.dart';
import '../../../core/widgets/bento_card.dart';

const _playfairQuote = TextStyle(
  fontFamily: 'PlayfairDisplay',
  fontSize: 32,
  fontWeight: FontWeight.w700,
  fontStyle: FontStyle.italic,
  height: 1.2,
);

const _playfairWatermark = TextStyle(
  fontFamily: 'PlayfairDisplay',
  fontSize: 160,
  fontWeight: FontWeight.w700,
  height: 1,
);

class MotivationCard extends StatelessWidget {
  const MotivationCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return BentoCard(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 14),
      borderRadius: 28,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Watermark quote icon
          Positioned(
            top: -32,
            left: -12,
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
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'DAILY MOTIVATION',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: c.onSurfaceVariant.withValues(alpha: 0.7),
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                '\u201cThe secret of getting ahead is getting started.\u201d',
                style: _playfairQuote.copyWith(
                  color: c.onSurface,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 1,
                    color: c.outlineVariant,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Mark Twain',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      fontStyle: FontStyle.italic,
                      color: c.onSurfaceVariant,
                    ),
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

