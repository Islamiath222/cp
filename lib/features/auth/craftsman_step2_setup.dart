import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/services/providers.dart';
import '../../core/theme/app_theme.dart';

class CraftsmanStep2Setup extends ConsumerStatefulWidget {
  const CraftsmanStep2Setup({super.key});

  @override
  ConsumerState<CraftsmanStep2Setup> createState() =>
      _CraftsmanStep2SetupState();
}

class _CraftsmanStep2SetupState extends ConsumerState<CraftsmanStep2Setup> {
  bool? _homeService;
  final TextEditingController _nameCtrl = TextEditingController();
  bool _loading = false;

  Future<void> _submit() async {
    if (_homeService == null || _nameCtrl.text.trim().isEmpty) return;

    setState(() => _loading = true);

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final firestore = ref.read(firestoreServiceProvider);

      await firestore.updateUser(uid, {
        'homeServiceAvailable': _homeService,
        'name': _nameCtrl.text.trim(),
        'onboardingStep': 2,
      });

      if (!mounted) return;
      context.go('/location');
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Set up your business",
                style: GoogleFonts.syne(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Tell us how you work and your business name",
                style: GoogleFonts.dmSans(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 30),

              Text(
                "Do you offer home service?",
                style: GoogleFonts.syne(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),

              _choiceCard(
                label: 'Yes, I visit customers',
                icon: Icons.home_outlined,
                selected: _homeService == true,
                onTap: () => setState(() => _homeService = true),
              ),
              const SizedBox(height: 10),
              _choiceCard(
                label: 'No, customers come to me',
                icon: Icons.store_outlined,
                selected: _homeService == false,
                onTap: () => setState(() => _homeService = false),
              ),

              const SizedBox(height: 30),

              Text(
                "Business name",
                style: GoogleFonts.syne(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _nameCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "e.g. Kwame Electrical Works",
                  hintStyle: TextStyle(color: AppColors.textSecondary),
                  filled: true,
                  fillColor: AppColors.surface1,
                  prefixIcon: const Icon(Icons.work_outline,
                      color: Colors.white70),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "You can use your personal name if you don't have one.",
                style: GoogleFonts.dmSans(
                  color: AppColors.textTertiary,
                  fontSize: 11,
                ),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.pink,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          "Continue",
                          style: GoogleFonts.syne(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _choiceCard({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.pinkSoft : AppColors.surface1,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.pink : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Icon(icon,
                color:
                    selected ? AppColors.pink : AppColors.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.dmSans(
                  color:
                      selected ? AppColors.pink : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle, color: AppColors.pink),
          ],
        ),
      ),
    );
  }
}