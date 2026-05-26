import 'package:flutter/material.dart';
import '../../../theme/app_text_styles.dart';
import '../../../theme/theme_extensions.dart';

class DateStrip extends StatefulWidget {
  const DateStrip({super.key});

  @override
  State<DateStrip> createState() => _DateStripState();
}

class _DateStripState extends State<DateStrip> {
  int _selectedIndex = 0;

  static const _days = [
    _DayData('MON', '12'),
    _DayData('TUE', '13'),
    _DayData('WED', '14'),
    _DayData('THU', '15'),
    _DayData('FRI', '16'),
    _DayData('SAT', '17'),
    _DayData('SUN', '18'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        itemCount: _days.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final day = _days[i];
          final isActive = i == _selectedIndex;
          return GestureDetector(
            onTap: () => setState(() => _selectedIndex = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              width: 58,
              decoration: BoxDecoration(
                color: isActive
                    ? c.primary
                    : c.surfaceContainer,
                borderRadius: BorderRadius.circular(14),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: c.primary.withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    day.dayName,
                    style: AppTextStyles.labelLg(
                      color: isActive
                          ? c.onPrimary.withValues(alpha: 0.8)
                          : c.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    day.date,
                    style: AppTextStyles.headlineMd(
                      color: isActive
                          ? c.onPrimary
                          : c.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DayData {
  final String dayName;
  final String date;
  const _DayData(this.dayName, this.date);
}
