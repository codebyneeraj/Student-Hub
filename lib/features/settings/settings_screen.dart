import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_text_styles.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'StudentHub',
          style: AppTextStyles.headlineLgMobile(color: AppColors.primary),
        ),
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.settings_outlined, color: AppColors.primary, size: 24),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Title
            Text('Settings', style: AppTextStyles.headlineMd(color: AppColors.onSurface)),
            const SizedBox(height: 4),
            Text('Manage your preferences and security', style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant)),
            const SizedBox(height: 28),

            // Account Section
            const _SectionLabel('ACCOUNT'),
            const SizedBox(height: 10),
            _SettingsGroup(
              children: [
                _SettingsTile(
                  icon: Icons.lock_reset_rounded,
                  label: 'Change Password',
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.outline, size: 22),
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Appearance Section
            const _SectionLabel('APPEARANCE'),
            const SizedBox(height: 10),
            _SettingsGroup(
              children: [
                _SettingsTile(
                  icon: Icons.dark_mode_outlined,
                  label: 'Dark Mode',
                  trailing: Switch(
                    value: _darkMode,
                    onChanged: (v) => setState(() => _darkMode = v),
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.primary,
                    inactiveThumbColor: Colors.white,
                    inactiveTrackColor: AppColors.outlineVariant,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onTap: () => setState(() => _darkMode = !_darkMode),
                  hasDivider: true,
                ),
                _SettingsTile(
                  icon: Icons.text_fields_rounded,
                  label: 'Text Size',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Medium', style: AppTextStyles.labelLg(color: AppColors.onSurfaceVariant)),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.outline, size: 22),
                    ],
                  ),
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Privacy & Security
            const _SectionLabel('PRIVACY & SECURITY'),
            const SizedBox(height: 10),
            _SettingsGroup(
              children: [
                _SettingsTile(
                  icon: Icons.security_outlined,
                  label: 'Data Privacy',
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.outline, size: 22),
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 24),

            // About
            const _SectionLabel('ABOUT'),
            const SizedBox(height: 10),
            _SettingsGroup(
              children: [
                _SettingsTile(
                  icon: Icons.info_outline_rounded,
                  label: 'App Version',
                  trailing: Text('2.4.1 (Stable)', style: AppTextStyles.labelLg(color: AppColors.onSurfaceVariant)),
                  hasDivider: true,
                ),
                _SettingsTile(
                  icon: Icons.description_outlined,
                  label: 'Terms of Service',
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.outline, size: 22),
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Logout
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.logout_rounded, color: AppColors.error),
              label: Text('Logout', style: AppTextStyles.headlineMd(color: AppColors.error)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: AppColors.error, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                minimumSize: const Size(double.infinity, 0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.labelLg(color: AppColors.onSurfaceVariant).copyWith(letterSpacing: 1.2),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;
  const _SettingsGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.3), width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 22),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(label, style: AppTextStyles.bodyLg(color: AppColors.onSurface)),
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
            color: AppColors.outlineVariant.withValues(alpha: 0.3),
          ),
      ],
    );
  }
}
