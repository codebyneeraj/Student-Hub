import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/app_text_styles.dart';

class NoteCard extends StatelessWidget {
  final String tag;
  final Color tagBg;
  final Color tagText;
  final String timestamp;
  final String title;
  final String preview;
  final String? imageUrl;
  final bool showOpenNote;

  const NoteCard({
    super.key,
    required this.tag,
    required this.tagBg,
    required this.tagText,
    required this.timestamp,
    required this.title,
    required this.preview,
    this.imageUrl,
    this.showOpenNote = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.outlineVariant.withValues(alpha: 0.25),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Optional image header
            if (imageUrl != null)
              Container(
                height: 110,
                width: double.infinity,
                color: AppColors.surfaceContainerHigh,
                child: Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.surfaceContainerHigh,
                    child: const Icon(Icons.image_outlined,
                        color: AppColors.outlineVariant),
                  ),
                ),
              ),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tag + timestamp
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: tagBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tag,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: tagText,
                          ),
                        ),
                      ),
                      Text(
                        timestamp,
                        style: AppTextStyles.labelLg(
                          color: AppColors.onSurfaceVariant.withValues(alpha: 0.6),
                        ).copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: AppTextStyles.headlineMd(color: AppColors.onSurface),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    preview,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMd(
                        color: AppColors.onSurfaceVariant),
                  ),
                  // Open note link
                  if (showOpenNote) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.description_rounded,
                            color: AppColors.primary, size: 15),
                        const SizedBox(width: 4),
                        Text(
                          'Open Note',
                          style: AppTextStyles.labelLg(
                              color: AppColors.primary),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
