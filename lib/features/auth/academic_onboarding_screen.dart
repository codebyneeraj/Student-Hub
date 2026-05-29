import 'package:flutter/material.dart';
import '../../app_shell.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/theme_extensions.dart';
import '../../core/services/supabase_service.dart';
import 'widgets/auth_header.dart';
import 'widgets/auth_text_field.dart';

class AcademicOnboardingScreen extends StatefulWidget {
  final String userId;

  const AcademicOnboardingScreen({
    super.key,
    required this.userId,
  });

  @override
  State<AcademicOnboardingScreen> createState() => _AcademicOnboardingScreenState();
}

class _AcademicOnboardingScreenState extends State<AcademicOnboardingScreen> {
  final _rollNumberController = TextEditingController();
  final _semesterKey = GlobalKey<FormFieldState<int>>();
  int? _selectedSemester;
  String? _decodedBranch;
  int? _decodedYear;
  bool _isLoading = false;
  String? _errorMessage;

  final Map<String, String> _branchDigitNames = {
    '1': 'Civil',
    '2': 'Mechanical',
    '3': 'Computer',
    '4': 'Electronics',
  };

  @override
  void initState() {
    super.initState();
    _rollNumberController.addListener(_onRollNumberChanged);
  }

  @override
  void dispose() {
    _rollNumberController.removeListener(_onRollNumberChanged);
    _rollNumberController.dispose();
    super.dispose();
  }

  void _onRollNumberChanged() {
    final text = _rollNumberController.text.trim().toUpperCase();
    if (text.startsWith('CO') && text.length >= 5) {
      final branchDigit = text.substring(4, 5);
      
      // Extract branch
      String? newBranch;
      if (_branchDigitNames.containsKey(branchDigit)) {
        newBranch = _branchDigitNames[branchDigit];
      }

      // Extract year
      int? newYear;
      try {
        final yearDigits = int.parse(text.substring(2, 4));
        final now = DateTime.now();
        int currentYearDigits = now.year % 100;
        if (now.month >= 7) {
          currentYearDigits += 1;
        }
        final diff = currentYearDigits - yearDigits;
        if (diff <= 0) {
          newYear = 1;
        } else if (diff >= 4) {
          newYear = 4;
        } else {
          newYear = diff;
        }
      } catch (_) {}

      if (_decodedBranch != newBranch || _decodedYear != newYear) {
        setState(() {
          _decodedBranch = newBranch;
          _decodedYear = newYear;
        });
      }
    } else {
      if (_decodedBranch != null || _decodedYear != null) {
        setState(() {
          _decodedBranch = null;
          _decodedYear = null;
        });
      }
    }
  }

  Future<void> _submit() async {
    final rollNumber = _rollNumberController.text.trim().toUpperCase();
    
    if (rollNumber.isEmpty || _selectedSemester == null) {
      setState(() {
        _errorMessage = 'Please fill in all academic details.';
      });
      return;
    }

    if (_decodedBranch == null) {
      setState(() {
        _errorMessage = 'Invalid Roll Number (must be like CO23345).';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await SupabaseService.instance.completeOnboarding(
        userId: widget.userId,
        rollNumber: rollNumber,
        branch: _decodedBranch!,
        semester: _selectedSemester!,
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AppShell()),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to save details: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const AuthHeader(
                  title: 'Academic Setup',
                  description: 'Complete your profile to customize your campus hub.',
                  useCursiveTitle: false,
                ),
                const SizedBox(height: 24),
                _buildFormCard(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: c.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: c.outlineVariant.withValues(alpha: 0.6),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: c.primary.withValues(alpha: 0.03),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _errorMessage!,
                style: AppTextStyles.bodyMd(color: c.onErrorContainer)
                    .copyWith(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Roll Number
          AuthTextField(
            label: 'ROLL NUMBER',
            hintText: 'e.g. CO23315',
            prefixIcon: Icons.badge_outlined,
            controller: _rollNumberController,
            textCapitalization: TextCapitalization.characters,
          ),

          const SizedBox(height: 12),

          // Dynamic Decoded Feedback Badge
          if (_decodedBranch != null && _decodedYear != null) ...[
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: c.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: c.primary.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: c.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DECODED DETAILS',
                          style: AppTextStyles.labelLg(color: c.primary)
                              .copyWith(fontWeight: FontWeight.w700, fontSize: 10, letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$_decodedBranch Engineering • Year $_decodedYear',
                          style: AppTextStyles.bodyMd(color: c.onSurface)
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Semester Dropdown
          _buildSemesterDropdown(context),

          const SizedBox(height: 24),

          // Submit Button
          _buildSubmitButton(context),
        ],
      ),
    );
  }

  Widget _buildSemesterDropdown(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CURRENT SEMESTER',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
            color: c.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          key: _semesterKey,
          initialValue: _selectedSemester,
          isExpanded: true,
          hint: Text(
            'Select your semester',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: c.onSurfaceVariant.withValues(alpha: 0.6),
            ),
          ),
          dropdownColor: c.surfaceContainerLowest,
          icon: Icon(Icons.arrow_drop_down_rounded, color: c.onSurfaceVariant),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: c.onSurface,
          ),
          decoration: InputDecoration(
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 14, right: 10),
              child: Icon(
                Icons.calendar_month_outlined,
                size: 20,
                color: c.onSurfaceVariant,
              ),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 44,
              minHeight: 44,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: c.outlineVariant.withValues(alpha: 0.7),
                width: 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: c.outlineVariant.withValues(alpha: 0.7),
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: c.primary,
                width: 1.5,
              ),
            ),
            filled: true,
            fillColor: c.surfaceContainerLowest,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          items: List.generate(8, (index) => index + 1).map((sem) {
            return DropdownMenuItem<int>(
              value: sem,
              child: Text(
                'Semester $sem',
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedSemester = value;
            });
          },
        ),
      ],
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    final c = context.colors;
    return Container(
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          colors: [
            c.primaryContainer,
            c.primary,
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: c.primary.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                'Complete Setup',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: c.onPrimary,
                ),
              ),
      ),
    );
  }
}
