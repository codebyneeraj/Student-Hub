import 'package:flutter/material.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/theme_extensions.dart';
import '../../core/services/supabase_service.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _profile;
  String _userEmail = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = SupabaseService.instance.currentUser;
    if (user == null) return;

    _userEmail = user.email ?? 'student@studenthub.edu';

    try {
      final data = await SupabaseService.instance.getProfile(user.id);
      if (mounted) {
        setState(() {
          _profile = data;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleLogout() async {
    setState(() {
      _isLoading = true;
    });
    try {
      await SupabaseService.instance.signOut();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logout failed: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: colors.surface,
        appBar: AppBar(
          backgroundColor: colors.surface,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: colors.onSurface),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final String name = _profile?['full_name'] ?? 'Student';
    final String rollNo = _profile?['roll_number'] ?? '—';
    final String branch = _profile?['branch'] ?? 'Computer';
    final int year = _profile?['year'] as int? ?? 1;
    final int semester = _profile?['current_semester'] as int? ?? 1;
    final double cgpa = double.tryParse((_profile?['cgpa'] ?? 0.0).toString()) ?? 0.0;
    final String rank = _profile?['class_rank_pct'] ?? '—';

    // Map year index to wording
    final List<String> yearNames = ['1st Year', '2nd Year', '3rd Year', '4th Year'];
    final String yearName = (year >= 1 && year <= 4) ? yearNames[year - 1] : '$year Year';

    return Scaffold(
      backgroundColor: colors.surface,
      body: RefreshIndicator(
        onRefresh: _loadProfile,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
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
                  child: Icon(Icons.account_circle_outlined, color: colors.primary, size: 26),
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
              // Profile Card
              _ProfileCard(
                name: name,
                rollNo: rollNo,
              ),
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
                    Text(
                      '$branch Engineering',
                      style: AppTextStyles.bodyLg(color: colors.onSurface).copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('YEAR', style: AppTextStyles.labelLg(color: colors.onSurfaceVariant)),
                              const SizedBox(height: 4),
                              Text(yearName, style: AppTextStyles.bodyLg(color: colors.onSurface).copyWith(fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('SEMESTER', style: AppTextStyles.labelLg(color: colors.onSurfaceVariant)),
                              const SizedBox(height: 4),
                              Text('Semester $semester', style: AppTextStyles.bodyLg(color: colors.onSurface).copyWith(fontWeight: FontWeight.w700)),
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
              _GpaProgressCard(
                cgpa: cgpa,
                rank: rank,
              ),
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
                    _ContactRow(icon: Icons.email_outlined, label: 'Email', value: _userEmail),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Logout Button
              OutlinedButton.icon(
                onPressed: _handleLogout,
                icon: Icon(Icons.logout_rounded, color: colors.error),
                label: Text('Logout', style: AppTextStyles.headlineMd(color: colors.error)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: colors.error, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                ),
              ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final String name;
  final String rollNo;

  const _ProfileCard({required this.name, required this.rollNo});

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
          Text(name, style: AppTextStyles.headlineMd(color: colors.onSurface).copyWith(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text('Roll no: $rollNo', style: AppTextStyles.bodyMd(color: colors.onSurfaceVariant)),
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
  final double cgpa;
  final String rank;

  const _GpaProgressCard({required this.cgpa, required this.rank});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Map CGPA out of 10 to standard 0.0 to 1.0 progress bar factor
    final double fraction = (cgpa > 0.0 && cgpa <= 10.0) ? cgpa / 10.0 : 0.0;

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
              Text(
                cgpa > 0.0 ? cgpa.toStringAsFixed(2) : '—', 
                style: AppTextStyles.display(color: colors.primary).copyWith(fontSize: 28),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 8,
              backgroundColor: colors.primary.withValues(alpha: 0.18),
              valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
            ),
          ),
          const SizedBox(height: 8),
          Text(rank, style: AppTextStyles.labelLg(color: colors.primary)),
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
