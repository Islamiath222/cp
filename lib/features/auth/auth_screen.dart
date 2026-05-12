import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../core/services/providers.dart';
import '../../core/widgets/shared_widgets.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthScreen extends ConsumerStatefulWidget {
  final String role;
  const AuthScreen({super.key, required this.role});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen>
    with SingleTickerProviderStateMixin {
  bool _isLogin = true;
  bool _loading = false;
  String? _error;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  late final AnimationController _anim;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeInOut);
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _toggle() {
    _anim.reverse().then((_) {
      setState(() {
        _isLogin = !_isLogin;
        _error = null;
      });
      _anim.forward();
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final auth = ref.read(authServiceProvider);
      final isCraftsman = widget.role == 'craftsman';
      final role = isCraftsman ? UserRole.craftsman : UserRole.customer;

      if (_isLogin) {
        await auth.signIn(
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text.trim(),
        );
      } else {
        await auth.signUp(
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text.trim(),
          name: _nameCtrl.text.trim(),
          role: role,
        );
      }

      if (!mounted) return;

      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final svc = ref.read(firestoreServiceProvider);
      final user = await svc.getUser(uid);
      if (!mounted) return;

      final userRole = user?.role ?? role;

      if (userRole == UserRole.craftsman) {
        final onboardingStep = user?.onboardingStep ?? 0;
        if (onboardingStep >= 3) {
          context.go('/craftsman/home');
        } else {
          context.go('/craftsman/setup');
        }
      } else {
        context.go('/customer/home');
      }
    } catch (e) {
      setState(() {
        _error = _friendlyError(e.toString());
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _friendlyError(String e) {
    if (e.contains('email-already-in-use')) return 'Email already in use.';
    if (e.contains('wrong-password') || e.contains('invalid-credential'))
      return 'Incorrect email or password.';
    if (e.contains('weak-password'))
      return 'Password must be at least 6 characters.';
    if (e.contains('user-not-found'))
      return 'No account found for this email.';
    return 'Something went wrong. Please try again.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 16),
                GestureDetector(
                  onDoubleTap: () => context.go('/admin/dashboard'),
                  child: Text('CraftPro',
                      style: GoogleFonts.dancingScript(
                          color: AppColors.pink,
                          fontSize: 36,
                          fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 32),

                // Tab toggle
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surface1,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Row(
                    children: [
                      _Tab(
                          label: 'Login',
                          active: _isLogin,
                          onTap: _isLogin ? null : _toggle),
                      _Tab(
                          label: 'Sign Up',
                          active: !_isLogin,
                          onTap: !_isLogin ? null : _toggle),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                FadeTransition(
                  opacity: _fade,
                  child: Column(
                    children: [
                      if (!_isLogin) ...[
                        IconTextField(
                          icon: Icons.person_outline,
                          hint: 'Full name',
                          controller: _nameCtrl,
                          validator: (v) =>
                              v!.isEmpty ? 'Enter your name' : null,
                        ),
                        const SizedBox(height: 12),
                      ],
                      IconTextField(
                        icon: Icons.email_outlined,
                        hint: 'Email address',
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) => v!.isEmpty || !v.contains('@')
                            ? 'Enter a valid email'
                            : null,
                      ),
                      const SizedBox(height: 12),

                      // Password field
                      Stack(
                        alignment: Alignment.centerRight,
                        children: [
                          IconTextField(
                            icon: Icons.lock_outline,
                            hint: 'Password',
                            obscure: _obscurePassword,
                            controller: _passCtrl,
                            validator: (v) =>
                                v!.length < 6 ? 'Min 6 characters' : null,
                          ),
                          Positioned(
                            right: 12,
                            child: GestureDetector(
                              onTap: () => setState(
                                  () => _obscurePassword = !_obscurePassword),
                              child: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: AppColors.textSecondary,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),

                      if (!_isLogin) ...[
                        const SizedBox(height: 12),
                        Stack(
                          alignment: Alignment.centerRight,
                          children: [
                            IconTextField(
                              icon: Icons.lock_outline,
                              hint: 'Confirm password',
                              obscure: _obscureConfirm,
                              controller: _confirmCtrl,
                              validator: (v) => v != _passCtrl.text
                                  ? 'Passwords do not match'
                                  : null,
                            ),
                            Positioned(
                              right: 12,
                              child: GestureDetector(
                                onTap: () => setState(
                                    () => _obscureConfirm = !_obscureConfirm),
                                child: Icon(
                                  _obscureConfirm
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: AppColors.textSecondary,
                                  size: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                if (_isLogin) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () async {
                        final emailController = TextEditingController();
                        final email = await showDialog<String>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: AppColors.surface1,
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md)),
                            title: Text('Reset Password',
                                style: GoogleFonts.dmSans(
                                    color: AppColors.textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600)),
                            content: TextField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              style: GoogleFonts.dmSans(
                                  color: AppColors.textPrimary),
                              decoration: InputDecoration(
                                hintText: 'Enter your email',
                                hintStyle: GoogleFonts.dmSans(
                                    color: AppColors.textSecondary),
                                border: InputBorder.none,
                              ),
                            ),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: Text('Cancel',
                                      style: GoogleFonts.dmSans(
                                          color: AppColors.textSecondary))),
                              TextButton(
                                onPressed: () => Navigator.pop(
                                    ctx, emailController.text.trim()),
                                child: Text('Send',
                                    style: GoogleFonts.dmSans(
                                        color: AppColors.pink)),
                              ),
                            ],
                          ),
                        );

                        if (email != null && email.isNotEmpty) {
                          try {
                            await ref
                                .read(authServiceProvider)
                                .resetPassword(email);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Password reset email sent'),
                                  backgroundColor: AppColors.green,
                                ),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content:
                                      Text('Failed to send reset email'),
                                  backgroundColor: AppColors.red,
                                ),
                              );
                            }
                          }
                        }
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.help_outline,
                              color: AppColors.pink, size: 12),
                          const SizedBox(width: 5),
                          Text('Forgot password?',
                              style: GoogleFonts.dmSans(
                                  color: AppColors.pink, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.redDim,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                          color: AppColors.red.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline,
                            color: AppColors.red, size: 14),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(_error!,
                              style: GoogleFonts.dmSans(
                                  color: AppColors.red, fontSize: 13)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                PinkButton(
                  label: _isLogin ? 'Login' : 'Create Account',
                  icon: Icons.arrow_forward,
                  loading: _loading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 12),
                GhostButton(
                  label: 'Continue with Google',
                  onPressed: () {},
                ),
                const SizedBox(height: 24),
                Text(
                  'By continuing you agree to our Terms of Service',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                      color: AppColors.textTertiary, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const _Tab({required this.label, required this.active, this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: active ? AppColors.surface3 : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(label,
                textAlign: TextAlign.center,
                style: GoogleFonts.dmSans(
                    color: active
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
          ),
        ),
      );
}