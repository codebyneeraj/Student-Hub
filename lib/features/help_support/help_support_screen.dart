import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_text_styles.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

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
            child: Icon(Icons.help_outline_rounded, color: AppColors.primary, size: 24),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Headline
            Text(
              'How can we help?',
              style: AppTextStyles.display(color: AppColors.onSurface).copyWith(fontSize: 28, height: 1.2),
            ),
            const SizedBox(height: 20),

            // Search Bar
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.4), width: 1),
              ),
              child: Row(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Icon(Icons.search_rounded, color: AppColors.outline, size: 22),
                  ),
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search for FAQs, topics, or issues...',
                        hintStyle: AppTextStyles.bodyMd(color: AppColors.outline),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      style: AppTextStyles.bodyMd(color: AppColors.onSurface),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Common Topics
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Common Topics', style: AppTextStyles.headlineMd(color: AppColors.onSurface)),
                Text(
                  'View All',
                  style: AppTextStyles.labelLg(color: AppColors.primary).copyWith(fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // 2x2 Grid
            Row(
              children: [
                Expanded(
                  child: _TopicCard(
                    icon: Icons.lock_outline_rounded,
                    iconBg: AppColors.primary.withValues(alpha: 0.12),
                    iconColor: AppColors.primary,
                    title: 'Login Issues',
                    subtitle: 'Reset password, MFA help.',
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: _TopicCard(
                    icon: Icons.sync_rounded,
                    iconBg: AppColors.surfaceContainerHighest,
                    iconColor: AppColors.onSurfaceVariant,
                    title: 'Grade Sync',
                    subtitle: 'LMS connection errors.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Full-width card
            const _TopicCardWide(
              icon: Icons.calendar_today_outlined,
              iconBg: AppColors.surfaceContainerHighest,
              iconColor: AppColors.onSurfaceVariant,
              title: 'Schedule Updates',
              subtitle: 'Classroom changes and holiday calendar notifications.',
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                const Expanded(
                  child: _TopicCard(
                    icon: Icons.phone_android_outlined,
                    iconBg: AppColors.surfaceContainerHighest,
                    iconColor: AppColors.onSurfaceVariant,
                    title: 'App Settings',
                    subtitle: 'Notifications, Dark mode.',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TopicCard(
                    icon: Icons.credit_card_outlined,
                    iconBg: AppColors.primary.withValues(alpha: 0.12),
                    iconColor: AppColors.primary,
                    title: 'Payments',
                    subtitle: 'Tuition & campus fees.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Still need help?
            Text('Still need help?', style: AppTextStyles.headlineMd(color: AppColors.onSurface)),
            const SizedBox(height: 14),

            _ContactTile(
              icon: Icons.email_outlined,
              title: 'Email Support',
              subtitle: 'Response within 24h',
              onTap: () {},
            ),
            const SizedBox(height: 10),
            _ContactTile(
              icon: Icons.phone_outlined,
              title: 'Phone Support',
              subtitle: 'Available 9am - 5pm',
              onTap: () {},
            ),
            const SizedBox(height: 32),

            // Footer
            Center(
              child: Column(
                children: [
                  Text(
                    'App Version 2.4.1 (Stable)',
                    style: AppTextStyles.labelLg(color: AppColors.outline),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Developed by StudentHub Team',
                    style: AppTextStyles.labelLg(color: AppColors.outline),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;

  const _TopicCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.3), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(height: 12),
              Text(title, style: AppTextStyles.bodyLg(color: AppColors.onSurface).copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(subtitle, style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopicCardWide extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;

  const _TopicCardWide({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.3), width: 1),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.bodyLg(color: AppColors.onSurface).copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: iconColor, size: 22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ContactTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.3), width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.onSurface, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.bodyLg(color: AppColors.onSurface).copyWith(fontWeight: FontWeight.w600)),
                    Text(subtitle, style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.outline, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
