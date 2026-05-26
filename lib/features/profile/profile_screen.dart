import 'package:flutter/material.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/theme_extensions.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        titleSpacing: 0,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: colors.surface,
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
            child: Icon(
              Icons.account_circle_outlined,
              color: colors.primary,
              size: 26,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Profile Card
            _ProfileCard(),
            const SizedBox(height: 16),
            // Academic Info Card
            _SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.school_outlined, color: colors.primary, size: 22),
                      const SizedBox(width: 10),
                      Text('Academic Info', style: AppTextStyles.headlineMd(color: colors.onSurface)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('MAJOR', style: AppTextStyles.labelLg(color: colors.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Text('Computer Science', style: AppTextStyles.bodyLg(color: colors.onSurface).copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('YEAR', style: AppTextStyles.labelLg(color: colors.onSurfaceVariant)),
                            const SizedBox(height: 4),
                            Text('3rd Year', style: AppTextStyles.bodyLg(color: colors.onSurface).copyWith(fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('SEMESTER', style: AppTextStyles.labelLg(color: colors.onSurfaceVariant)),
                            const SizedBox(height: 4),
                            Text('5th', style: AppTextStyles.bodyLg(color: colors.onSurface).copyWith(fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // GPA Progress Card
            _GpaProgressCard(),
            const SizedBox(height: 16),
            // Personal Details Card
            _SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.badge_outlined, color: colors.primary, size: 22),
                      const SizedBox(width: 10),
                      Text('Personal Details', style: AppTextStyles.headlineMd(color: colors.onSurface)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const _ContactRow(icon: Icons.email_outlined, label: 'Email', value: 'neeraj.s@studenthub.edu'),
                  const SizedBox(height: 12),
                  const _ContactRow(icon: Icons.phone_outlined, label: 'Phone', value: '+1 (555) 012-3456'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Logout Button
            OutlinedButton.icon(
              onPressed: () {},
              icon: Icon(Icons.logout_rounded, color: colors.error),
              label: Text('Logout', style: AppTextStyles.headlineMd(color: colors.error)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(color: colors.error, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return _SectionCard(
      child: Column(
        children: [
          // Avatar
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.primary, width: 2.5),
                  color: colors.surfaceContainerHighest,
                ),
                child: Icon(Icons.person_rounded, size: 60, color: colors.onSurfaceVariant),
              ),
              Positioned(
                bottom: 0,
                right: -4,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.primary,
                    border: Border.all(color: colors.surface, width: 2),
                  ),
                  child: const Icon(Icons.camera_alt_rounded, size: 16, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text('Neeraj', style: AppTextStyles.headlineMd(color: colors.onSurface).copyWith(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text('Roll no: XXXX', style: AppTextStyles.bodyMd(color: colors.onSurfaceVariant)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                elevation: 0,
              ),
              child: Text('Edit Profile', style: AppTextStyles.bodyLg(color: colors.onPrimary).copyWith(fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

class _GpaProgressCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.primary.withValues(alpha: 0.15), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.show_chart_rounded, color: colors.primary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text('GPA Progress', style: AppTextStyles.headlineMd(color: colors.onSurface)),
              ),
              Text('3.92', style: AppTextStyles.display(color: colors.primary).copyWith(fontSize: 28)),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: 3.92 / 4.0,
              minHeight: 8,
              backgroundColor: colors.primary.withValues(alpha: 0.18),
              valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
            ),
          ),
          const SizedBox(height: 8),
          Text('Top 5% of Department', style: AppTextStyles.labelLg(color: colors.primary)),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ContactRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: colors.onSurfaceVariant, size: 20),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTextStyles.labelLg(color: colors.onSurfaceVariant)),
            Text(value, style: AppTextStyles.bodyMd(color: colors.onSurface).copyWith(fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;
  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.3), width: 1),
      ),
      child: child,
    );
  }
}
