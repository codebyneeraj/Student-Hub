import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/app_text_styles.dart';

enum ClassType { lecture, lab, seminar, free }

class TimelineEvent {
  final String time;
  final ClassType type;
  final String? title;
  final IconData? locationIcon;
  final String? location;
  final bool isFree;

  const TimelineEvent({
    required this.time,
    required this.type,
    this.title,
    this.locationIcon,
    this.location,
    this.isFree = false,
  });
}

class TimelineItem extends StatelessWidget {
  final TimelineEvent event;
  final bool isFirst;
  final bool isLast;

  const TimelineItem({
    super.key,
    required this.event,
    this.isFirst = false,
    this.isLast = false,
  });

  Color get _dotColor {
    switch (event.type) {
      case ClassType.lecture:
      case ClassType.seminar:
        return AppColors.primary;
      case ClassType.lab:
        return AppColors.secondary;
      case ClassType.free:
        return AppColors.outlineVariant;
    }
  }

  String get _typeLabel {
    switch (event.type) {
      case ClassType.lecture:
        return 'LECTURE';
      case ClassType.lab:
        return 'LAB';
      case ClassType.seminar:
        return 'SEMINAR';
      case ClassType.free:
        return '';
    }
  }

  Color get _chipColor {
    switch (event.type) {
      case ClassType.lecture:
      case ClassType.seminar:
        return AppColors.primary;
      case ClassType.lab:
        return AppColors.secondary;
      case ClassType.free:
        return AppColors.outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (event.isFree) {
      return _buildFreeSlot();
    }
    return _buildClassSlot();
  }

  Widget _buildFreeSlot() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Time + dot column
          SizedBox(
            width: 52,
            child: Column(
              children: [
                Text(
                  event.time,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.outline,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: AppColors.outlineVariant, width: 2),
                    color: AppColors.surface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Free slot label
          Expanded(
            child: Opacity(
              opacity: 0.5,
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  border: Border.symmetric(
                    horizontal: BorderSide(
                      color: AppColors.outlineVariant.withValues(alpha: 0.5),
                      style: BorderStyle.solid,
                    ),
                  ),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  event.title ?? 'Free',
                  style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant)
                      .copyWith(fontStyle: FontStyle.italic),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassSlot() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Time + dot column
        SizedBox(
          width: 52,
          child: Column(
            children: [
              Text(
                event.time,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.outline,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _dotColor, width: 2),
                  color: AppColors.surface,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // Card
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.outlineVariant.withValues(alpha: 0.25),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _chipColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        _typeLabel,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: _chipColor,
                        ),
                      ),
                    ),
                    const Icon(Icons.more_vert_rounded,
                        color: AppColors.onSurfaceVariant, size: 18),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  event.title ?? '',
                  style: AppTextStyles.headlineMd(color: AppColors.onSurface),
                ),
                if (event.location != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        event.locationIcon ?? Icons.location_on_outlined,
                        color: AppColors.onSurfaceVariant,
                        size: 15,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        event.location!,
                        style: AppTextStyles.bodyMd(
                            color: AppColors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
