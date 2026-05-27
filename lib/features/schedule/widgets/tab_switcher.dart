import 'package:flutter/material.dart';
import '../../../theme/app_text_styles.dart';
import '../../../theme/theme_extensions.dart';

class TabSwitcher extends StatefulWidget {
  final List<String> tabs;
  final ValueChanged<int>? onTabChanged;

  const TabSwitcher({
    super.key,
    required this.tabs,
    this.onTabChanged,
  });

  @override
  State<TabSwitcher> createState() => _TabSwitcherState();
}

class _TabSwitcherState extends State<TabSwitcher> {
  int _activeTab = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: c.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tabWidth = constraints.maxWidth / widget.tabs.length;
          return Stack(
            children: [
              // Sliding pill indicator
              AnimatedPositioned(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOut,
                left: _activeTab * tabWidth,
                top: 0,
                bottom: 0,
                width: tabWidth,
                child: Container(
                  decoration: BoxDecoration(
                    color: c.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              // Tab labels
              Row(
                children: List.generate(widget.tabs.length, (i) {
                  final isActive = i == _activeTab;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _activeTab = i);
                      widget.onTabChanged?.call(i);
                    },
                    behavior: HitTestBehavior.opaque,
                    child: SizedBox(
                      width: tabWidth,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 200),
                            style: AppTextStyles.labelLg(
                              color: isActive
                                  ? c.onPrimary
                                  : c.onSurfaceVariant,
                            ),
                            child: Text(widget.tabs[i]),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}
