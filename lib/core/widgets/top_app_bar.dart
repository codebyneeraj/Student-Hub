import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/theme_extensions.dart';
import '../../main.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/help_support/help_support_screen.dart';

class StudentHubAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const StudentHubAppBar({super.key, this.title = 'StudentHub'});

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppBar(
      titleSpacing: 20,
      elevation: 0,
      backgroundColor: c.surface.withValues(alpha: 0.88),
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: context.isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: context.isDark ? Brightness.dark : Brightness.light,
      ),
      title: Text(
        title,
        style: AppTextStyles.headlineLgMobile(
          color: c.primary,
        ),
      ),
      actions: const [
        Padding(
          padding: EdgeInsets.only(right: 20),
          child: AppBarMenuButton(),
        ),
      ],
    );
  }
}

class AppBarMenuButton extends StatefulWidget {
  const AppBarMenuButton({super.key});
  @override
  State<AppBarMenuButton> createState() => _AppBarMenuButtonState();
}

class _AppBarMenuButtonState extends State<AppBarMenuButton> {
  bool _pressed = false;

  void _showDropdown(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss Dropdown',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, anim1, anim2) {
        // Only the menu card — blur is handled in transitionBuilder
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(context).pop(),
          child: Stack(
            children: [
              Positioned(
                top: 70,
                right: 20,
                child: GestureDetector(
                  onTap: () {}, // Prevent dismissal when tapping inside the card
                  child: Material(
                    color: Colors.transparent,
                    child: _DropdownMenuContent(
                      isDark: themeProvider.themeMode == ThemeMode.dark,
                      onDarkChanged: (val) {
                        themeProvider.setThemeMode(
                          val ? ThemeMode.dark : ThemeMode.light,
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        final curve = CurvedAnimation(parent: anim1, curve: Curves.easeOutCubic);
        return Stack(
          children: [
            // Full-screen blur that animates with anim1 (sigma 0 → 6)
            AnimatedBuilder(
              animation: anim1,
              builder: (context, _) {
                final t = anim1.value;
                return BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: 6.0 * t,
                    sigmaY: 6.0 * t,
                  ),
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.22 * t),
                  ),
                );
              },
            ),
            // Menu card: scale from top-right + fade
            ScaleTransition(
              scale: Tween<double>(begin: 0.92, end: 1.0).animate(curve),
              alignment: const Alignment(0.85, -0.9),
              child: FadeTransition(
                opacity: curve,
                child: child,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        _showDropdown(context);
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: c.surfaceContainer,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Icon(
            Icons.menu_rounded,
            color: c.onSurface,
            size: 20,
          ),
        ),
      ),
    );
  }
}

class _DropdownMenuContent extends StatefulWidget {
  final bool isDark;
  final ValueChanged<bool> onDarkChanged;

  const _DropdownMenuContent({
    required this.isDark,
    required this.onDarkChanged,
  });

  @override
  State<_DropdownMenuContent> createState() => _DropdownMenuContentState();
}

class _DropdownMenuContentState extends State<_DropdownMenuContent> {
  late bool _isDark;

  @override
  void initState() {
    super.initState();
    _isDark = widget.isDark;
  }

  Widget _buildRow({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isTop = false,
  }) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: isTop
          ? const BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            )
          : BorderRadius.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Icon(
              icon,
              color: c.onSurface,
              size: 22,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyLg(color: c.onSurface).copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeRow({
    required IconData icon,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final c = context.colors;
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(28),
        bottomRight: Radius.circular(28),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            Icon(
              icon,
              color: c.onSurface,
              size: 22,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyLg(color: c.onSurface).copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(
              height: 32,
              child: IgnorePointer(
                child: Switch(
                  value: value,
                  onChanged: null,
                  activeThumbColor: Colors.white,
                  activeTrackColor: c.primary,
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: c.outlineVariant,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 240,
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: c.onSurface.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildRow(
            icon: Icons.account_circle_outlined,
            label: 'Profile',
            isTop: true,
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
          _buildRow(
            icon: Icons.settings_outlined,
            label: 'Settings',
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          Divider(
            height: 1,
            thickness: 1,
            color: c.outlineVariant.withValues(alpha: 0.3),
          ),
          _buildRow(
            icon: Icons.help_outline_rounded,
            label: 'Help & Support',
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HelpSupportScreen()),
              );
            },
          ),
          _buildThemeRow(
            icon: Icons.dark_mode_outlined,
            label: 'Dark Theme',
            value: _isDark,
            onChanged: (val) {
              setState(() {
                _isDark = val;
              });
              widget.onDarkChanged(val);
            },
          ),
        ],
      ),
    );
  }
}
