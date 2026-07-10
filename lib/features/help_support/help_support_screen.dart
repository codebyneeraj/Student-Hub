import 'package:flutter/material.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/theme_extensions.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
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
                child: Icon(Icons.help_outline_rounded, color: colors.primary, size: 24),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
            // Headline
            Text(
              'How can we help?',
              style: AppTextStyles.display(color: colors.onSurface).copyWith(fontSize: 28, height: 1.2),
            ),
            const SizedBox(height: 20),

            // Search Bar
            Container(
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.4), width: 1),
              ),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Icon(Icons.search_rounded, color: colors.outline, size: 22),
                  ),
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search for FAQs, topics, or issues...',
                        hintStyle: AppTextStyles.bodyMd(color: colors.outline),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      style: AppTextStyles.bodyMd(color: colors.onSurface),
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
                Text('Common Topics', style: AppTextStyles.headlineMd(color: colors.onSurface)),
                Text(
                  'View All',
                  style: AppTextStyles.labelLg(color: colors.primary).copyWith(fontSize: 13),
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
                    iconBg: colors.primary.withValues(alpha: 0.12),
                    iconColor: colors.primary,
                    title: 'Login Issues',
                    subtitle: 'Reset password, MFA help.',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TopicCard(
                    icon: Icons.sync_rounded,
                    iconBg: colors.surfaceContainerHighest,
                    iconColor: colors.onSurfaceVariant,
                    title: 'Grade Sync',
                    subtitle: 'LMS connection errors.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Full-width card
            _TopicCardWide(
              icon: Icons.calendar_today_outlined,
              iconBg: colors.surfaceContainerHighest,
              iconColor: colors.onSurfaceVariant,
              title: 'Schedule Updates',
              subtitle: 'Classroom changes and holiday calendar notifications.',
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _TopicCard(
                    icon: Icons.phone_android_outlined,
                    iconBg: colors.surfaceContainerHighest,
                    iconColor: colors.onSurfaceVariant,
                    title: 'App Settings',
                    subtitle: 'Notifications, Dark mode.',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TopicCard(
                    icon: Icons.credit_card_outlined,
                    iconBg: colors.primary.withValues(alpha: 0.12),
                    iconColor: colors.primary,
                    title: 'Payments',
                    subtitle: 'Tuition & campus fees.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Still need help?
            Text('Still need help?', style: AppTextStyles.headlineMd(color: colors.onSurface)),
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
                    style: AppTextStyles.labelLg(color: colors.outline),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Developed by StudentHub Team',
                    style: AppTextStyles.labelLg(color: colors.outline),
                  ),
                ],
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
    final colors = context.colors;
    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.3), width: 1),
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
              Text(title, style: AppTextStyles.bodyLg(color: colors.onSurface).copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(subtitle, style: AppTextStyles.bodyMd(color: colors.onSurfaceVariant)),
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
    final colors = context.colors;
    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.3), width: 1),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.bodyLg(color: colors.onSurface).copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: AppTextStyles.bodyMd(color: colors.onSurfaceVariant)),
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
    final colors = context.colors;
    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.3), width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: colors.onSurface, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.bodyLg(color: colors.onSurface).copyWith(fontWeight: FontWeight.w600)),
                    Text(subtitle, style: AppTextStyles.bodyMd(color: colors.onSurfaceVariant)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colors.outline, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
