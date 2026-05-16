import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/loading_button.dart';
import '../../models/models.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _craftController = TextEditingController();
  final _specializationController = TextEditingController();
  final _hourlyRateController = TextEditingController();

  String _selectedRole = 'customer';
  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;
  bool _isLoading = false;
  final List<String> _selectedSkills = [];

  static const List<String> _craftOptions = [
    'Carpenter', 'Electrician', 'Plumber', 'Painter', 'Mason',
    'Welder', 'Tiler', 'AC Technician', 'Mechanic', 'Tailor',
    'Photographer', 'Interior Designer', 'Landscaper', 'Roofer',
    'Glass Installer', 'Other',
  ];

  static const List<String> _allSkills = [
    'Furniture Making', 'Cabinet Making', 'Wood Carving', 'Electrical Wiring',
    'Solar Installation', 'Pipe Fitting', 'Waterproofing', 'House Painting',
    'Auto Painting', 'Bricklaying', 'Plastering', 'Metal Fabrication',
    'Tile Installation', 'Roof Repair', 'AC Repair', 'Refrigeration',
    'Engine Repair', 'Body Work', 'Sewing', 'Embroidery',
    'Wedding Photography', 'Portrait Photography', 'Interior Design', 'Landscaping',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _craftController.dispose();
    _specializationController.dispose();
    _hourlyRateController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final role = _selectedRole == 'craftsman'
          ? UserRole.craftsman
          : UserRole.customer;

      final response = await ref.read(authServiceProvider).signUp(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
            role: role,
          );

      if (!mounted) return;

      if (response.session == null) {
        // Email confirmation required — tell the user to check their inbox
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account created! Check your email to confirm, then sign in.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 6),
          ),
        );
        context.go('/auth/login');
        return;
      }

      if (_selectedRole == 'craftsman') {
        context.go('/craftsman/home');
      } else {
        context.go('/customer/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_friendlyError(e.toString())),
            backgroundColor: AppColors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _friendlyError(String e) {
    if (e.contains('User already registered') || e.contains('already registered')) {
      return 'Email already in use. Try signing in instead.';
    }
    if (e.contains('Password should be at least') || e.contains('weak')) {
      return 'Password must be at least 6 characters.';
    }
    if (e.contains('over_email_send_rate_limit') || e.contains('rate_limit') || e.contains('429')) {
      return 'Too many attempts — please wait a moment and try again.';
    }
    if (e.contains('network') || e.contains('timeout') || e.contains('SocketException')) {
      return 'Network error — check your connection and try again.';
    }
    return e.replaceAll('AuthApiException: ', '').replaceAll('AuthException: ', '').replaceAll('Exception: ', '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        title: const Text('Create Account',
            style: TextStyle(color: AppColors.textPrimary)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.pink),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Role Selection
                const Text('I am a...',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _RoleCard(
                        icon: Icons.person_rounded,
                        title: 'Customer',
                        subtitle: 'Looking for craftsmen',
                        isSelected: _selectedRole == 'customer',
                        onTap: () => setState(() => _selectedRole = 'customer'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _RoleCard(
                        icon: Icons.handyman_rounded,
                        title: 'Craftsman',
                        subtitle: 'Offering my services',
                        isSelected: _selectedRole == 'craftsman',
                        onTap: () =>
                            setState(() => _selectedRole = 'craftsman'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                const Text('Personal Information',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 12),

                CustomTextField(
                  controller: _nameController,
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  prefixIcon: Icons.person_outlined,
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Please enter your name' : null,
                ),
                const SizedBox(height: 12),

                CustomTextField(
                  controller: _emailController,
                  label: 'Email Address',
                  hint: 'Enter your email',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Enter your email';
                    if (!v.contains('@')) return 'Enter a valid email';
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                CustomTextField(
                  controller: _phoneController,
                  label: 'Phone Number',
                  hint: 'e.g. +233 20 000 0000',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),

                CustomTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'Min. 6 characters',
                  prefixIcon: Icons.lock_outlined,
                  obscureText: !_passwordVisible,
                  suffixIcon: IconButton(
                    icon: Icon(_passwordVisible
                        ? Icons.visibility_off
                        : Icons.visibility,
                        color: AppColors.textSecondary),
                    onPressed: () =>
                        setState(() => _passwordVisible = !_passwordVisible),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Enter a password';
                    if (v.length < 6) return 'Min 6 characters';
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                CustomTextField(
                  controller: _confirmPasswordController,
                  label: 'Confirm Password',
                  hint: 'Re-enter your password',
                  prefixIcon: Icons.lock_outlined,
                  obscureText: !_confirmPasswordVisible,
                  suffixIcon: IconButton(
                    icon: Icon(_confirmPasswordVisible
                        ? Icons.visibility_off
                        : Icons.visibility,
                        color: AppColors.textSecondary),
                    onPressed: () => setState(() =>
                        _confirmPasswordVisible = !_confirmPasswordVisible),
                  ),
                  validator: (v) {
                    if (v != _passwordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),

                // Craftsman fields
                if (_selectedRole == 'craftsman') ...[
                  const SizedBox(height: 24),
                  const Text('Professional Details',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    initialValue: _craftController.text.isEmpty
                        ? null
                        : _craftController.text,
                    dropdownColor: AppColors.surface1,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Your Craft / Trade',
                      labelStyle:
                          const TextStyle(color: AppColors.textSecondary),
                      prefixIcon: const Icon(Icons.build_rounded,
                          color: AppColors.pink),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    items: _craftOptions
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _craftController.text = v ?? ''),
                    validator: (v) =>
                        v == null ? 'Please select your craft' : null,
                  ),
                  const SizedBox(height: 12),

                  CustomTextField(
                    controller: _specializationController,
                    label: 'Specialization',
                    hint: 'e.g. Kitchen cabinets, Outdoor furniture',
                    prefixIcon: Icons.star_outline,
                  ),
                  const SizedBox(height: 12),

                  CustomTextField(
                    controller: _hourlyRateController,
                    label: 'Hourly Rate (GHS)',
                    hint: 'e.g. 50',
                    prefixIcon: Icons.attach_money,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),

                  const Text('Skills (select all that apply)',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _allSkills.map((skill) {
                      final isSelected = _selectedSkills.contains(skill);
                      return FilterChip(
                        label: Text(skill,
                            style: const TextStyle(fontSize: 12)),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedSkills.add(skill);
                            } else {
                              _selectedSkills.remove(skill);
                            }
                          });
                        },
                        selectedColor: AppColors.pink.withValues(alpha: 0.15),
                        checkmarkColor: AppColors.pink,
                        labelStyle: TextStyle(
                            color: isSelected
                                ? AppColors.pink
                                : AppColors.textSecondary),
                      );
                    }).toList(),
                  ),
                ],

                const SizedBox(height: 32),

                LoadingButton(
                  onPressed: _handleRegister,
                  isLoading: _isLoading,
                  text: 'Create Account',
                ),

                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Already have an account? ',
                        style: TextStyle(color: AppColors.textSecondary)),
                    GestureDetector(
                      onTap: () => context.go('/auth/login'),
                      child: const Text('Sign In',
                          style: TextStyle(
                              color: AppColors.pink,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.pink.withValues(alpha: 0.1)
              : AppColors.surface1,
          border: Border.all(
            color: isSelected ? AppColors.pink : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.pink.withValues(alpha: 0.15),
                    blurRadius: 8,
                  ),
                ]
              : [],
        ),
        child: Column(
          children: [
            Icon(icon,
                size: 36,
                color: isSelected
                    ? AppColors.pink
                    : AppColors.textSecondary),
            const SizedBox(height: 8),
            Text(title,
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: isSelected
                        ? AppColors.pink
                        : AppColors.textPrimary)),
            const SizedBox(height: 4),
            Text(subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}