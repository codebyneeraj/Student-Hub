import 'package:flutter/material.dart';
import '../../app_shell.dart';
import '../../theme/theme_extensions.dart';
import 'widgets/auth_header.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/social_login_row.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _rollNumberController = TextEditingController();
  final _passwordController = TextEditingController();
  final _branchKey = GlobalKey<FormFieldState<String>>();
  String? _selectedBranch;

  final Map<String, String> _branches = {
    '1': 'Civil',
    '2': 'Mechanical',
    '3': 'Computer',  
    '4': 'Electronics',
    '5': 'Electrical',
  };

  @override
  void initState() {
    super.initState();
    _rollNumberController.addListener(_onRollNumberChanged);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _rollNumberController.removeListener(_onRollNumberChanged);
    _rollNumberController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onRollNumberChanged() {
    final text = _rollNumberController.text.trim().toUpperCase();
    if (text.startsWith('CO') && text.length >= 5) {
      final branchDigit = text.substring(4, 5);
      if (_branches.containsKey(branchDigit)) {
        final newBranch = _branches[branchDigit];
        if (_selectedBranch != newBranch) {
          setState(() {
            _selectedBranch = newBranch;
          });
          _branchKey.currentState?.didChange(newBranch);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),

              // Shared Auth Header
              const AuthHeader(
                title: 'Join StudentHub',
                description: 'Start managing your campus life today.',
                useCursiveTitle: false,
              ),

              const SizedBox(height: 24),

              // Form card
              _buildFormCard(context),

              const SizedBox(height: 28),

              // Bottom link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: c.onSurfaceVariant,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Text(
                      'Log In',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: c.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard(BuildContext context) {
    final c = context.colors;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      decoration: BoxDecoration(
        color: c.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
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
          // Full Name
          AuthTextField(
            label: 'FULL NAME',
            hintText: 'Enter your name',
            prefixIcon: Icons.person_outline_rounded,
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
          ),

          const SizedBox(height: 16),

          // Email
          AuthTextField(
            label: 'EMAIL ADDRESS',
            hintText: 'Enter your email',
            prefixIcon: Icons.mail_outline_rounded,
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
          ),

          const SizedBox(height: 16),

          // Roll Number
          AuthTextField(
            label: 'ROLL NUMBER',
            hintText: 'e.g. CO25343',
            prefixIcon: Icons.badge_outlined,
            controller: _rollNumberController,
            textCapitalization: TextCapitalization.characters,
          ),

          const SizedBox(height: 16),

          // Branch
          _buildBranchDropdown(context),

          const SizedBox(height: 16),

          // Password
          AuthTextField(
            label: 'PASSWORD',
            hintText: 'Minimum 8 characters',
            prefixIcon: Icons.lock_outline_rounded,
            controller: _passwordController,
            obscureText: true,
          ),

          const SizedBox(height: 24),

          // Sign Up Button
          _buildSignupButton(context),

          const SizedBox(height: 20),

          // Divider
          _buildDivider(),

          const SizedBox(height: 16),

          // Social login buttons row
          const SocialLoginRow(),
        ],
      ),
    );
  }

  Widget _buildSignupButton(BuildContext context) {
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
        onPressed: () {
          // TODO: Replace with real auth logic
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const AppShell()),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        child: Text(
          'Sign Up',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: c.onPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    final c = context.colors;
    return Row(
      children: [
        Expanded(
          child: Divider(
            color: c.outlineVariant,
            thickness: 1,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'OR CONTINUE WITH',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: c.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Divider(
            color: c.outlineVariant,
            thickness: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildBranchDropdown(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'BRANCH',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
            color: c.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          key: _branchKey,
          initialValue: _selectedBranch,
          isExpanded: true,
          hint: Text(
            'Select your branch',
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
                Icons.account_tree_outlined,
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
          items: _branches.values.map((branch) {
            return DropdownMenuItem<String>(
              value: branch,
              child: Text(
                branch,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedBranch = value;
            });
          },
        ),
      ],
    );
  }
}
