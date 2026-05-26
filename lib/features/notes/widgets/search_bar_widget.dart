import 'package:flutter/material.dart';
import '../../../theme/app_text_styles.dart';
import '../../../theme/theme_extensions.dart';

class NotesSearchBar extends StatelessWidget {
  const NotesSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: c.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded,
              color: c.onSurfaceVariant, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              style: AppTextStyles.bodyMd(color: c.onSurface),
              decoration: InputDecoration(
                hintText: 'Search your notes...',
                hintStyle: AppTextStyles.bodyMd(
                  color: c.onSurfaceVariant.withValues(alpha: 0.6),
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
              cursorColor: c.primary,
            ),
          ),
          Icon(Icons.tune_rounded,
              color: c.onSurfaceVariant, size: 20),
        ],
      ),
    );
  }
}
