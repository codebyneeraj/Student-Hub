import 'package:flutter/material.dart';
import '../../main.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/theme_extensions.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDark;

    return Scaffold(
      backgroundColor: colors.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            titleSpacing: 0,
            backgroundColor: colors.surface,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            floating: true,
            snap: true,
            expandedHeight: 60,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_rounded, color: colors.onSurface),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'StudentHub',
              style: AppTextStyles.headlineLgMobile(color: colors.primary),
            ),
            centerTitle: true,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Icon(Icons.settings_outlined, color: colors.primary, size: 24),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text('Settings', style: AppTextStyles.headlineMd(color: colors.onSurface)),
                const SizedBox(height: 4),
                Text('Manage your preferences and security', style: AppTextStyles.bodyMd(color: colors.onSurfaceVariant)),
                const SizedBox(height: 28),
                const _SectionLabel('ACCOUNT'),
                const SizedBox(height: 10),
                _SettingsGroup(
                  children: [
                    _SettingsTile(
                      icon: Icons.lock_reset_rounded,
                      label: 'Change Password',
                      trailing: Icon(Icons.chevron_right_rounded, color: colors.outline, size: 22),
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const _SectionLabel('APPEARANCE'),
                const SizedBox(height: 10),
                _SettingsGroup(
                  children: [
                    _SettingsTile(
                      icon: Icons.dark_mode_outlined,
                      label: 'Dark Mode',
                      trailing: IgnorePointer(
                        child: Switch(
                          value: isDark,
                          onChanged: null,
                          activeThumbColor: Colors.white,
                          activeTrackColor: colors.primary,
                          inactiveThumbColor: Colors.white,
                          inactiveTrackColor: colors.outlineVariant,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                      onTap: () => themeProvider.setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark),
                      hasDivider: true,
                    ),
                    _SettingsTile(
                      icon: Icons.text_fields_rounded,
                      label: 'Text Size',
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Medium', style: AppTextStyles.labelLg(color: colors.onSurfaceVariant)),
                          const SizedBox(width: 4),
                          Icon(Icons.chevron_right_rounded, color: colors.outline, size: 22),
                        ],
                      ),
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const _SectionLabel('PRIVACY & SECURITY'),
                const SizedBox(height: 10),
                _SettingsGroup(
                  children: [
                    _SettingsTile(
                      icon: Icons.security_outlined,
                      label: 'Data Privacy',
                      trailing: Icon(Icons.chevron_right_rounded, color: colors.outline, size: 22),
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const _SectionLabel('ABOUT'),
                const SizedBox(height: 10),
                _SettingsGroup(
                  children: [
                    _SettingsTile(
                      icon: Icons.info_outline_rounded,
                      label: 'App Version',
                      trailing: Text('2.4.1 (Stable)', style: AppTextStyles.labelLg(color: colors.onSurfaceVariant)),
                      hasDivider: true,
                    ),
                    _SettingsTile(
                      icon: Icons.description_outlined,
                      label: 'Terms of Service',
                      trailing: Icon(Icons.chevron_right_rounded, color: colors.outline, size: 22),
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: Icon(Icons.logout_rounded, color: colors.error),
                  label: Text('Logout', style: AppTextStyles.headlineMd(color: colors.error)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: colors.error, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                    minimumSize: const Size(double.infinity, 0),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Text(
      text,
      style: AppTextStyles.labelLg(color: colors.onSurfaceVariant).copyWith(letterSpacing: 1.2),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;
  const _SettingsGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.3), width: 1),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget trailing;
  final VoidCallback? onTap;
  final bool hasDivider;

  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.trailing,
    this.onTap,
    this.hasDivider = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Icon(icon, color: colors.primary, size: 22),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(label, style: AppTextStyles.bodyLg(color: colors.onSurface)),
                ),
                trailing,
              ],
            ),
          ),
        ),
        if (hasDivider)
          Divider(
            height: 1,
            thickness: 1,
            indent: 20,
            endIndent: 20,
            color: colors.outlineVariant.withValues(alpha: 0.3),
          ),
      ],
    );
  }
}
