import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../core/services/providers.dart';
import '../../core/widgets/shared_widgets.dart';

class RoleSelectionScreen extends ConsumerWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedRoleProvider);

    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 32),
                Text('CraftPro',
                    style: GoogleFonts.dancingScript(
                        color: AppColors.pink,
                        fontSize: 36,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 36),
                Text('Choose Your Role',
                    style: GoogleFonts.syne(
                        color: AppColors.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text('Select how you want to use CraftPro',
                    style: GoogleFonts.dmSans(
                        color: AppColors.textSecondary, fontSize: 14)),
                const SizedBox(height: 40),

                _RoleCard(
                  imagePath: 'assets/images/Image1.png',
                  title: 'Craftsman',
                  description: 'Offer services and grow your business.',
                  selected: selected == UserRole.craftsman,
                  onTap: () => ref.read(selectedRoleProvider.notifier).state =
                      UserRole.craftsman,
                ),
                const SizedBox(height: 14),
                _RoleCard(
                  imagePath: 'assets/images/image2.png',
                  title: 'Customer',
                  description: 'Find skilled professionals near you.',
                  selected: selected == UserRole.customer,
                  onTap: () => ref.read(selectedRoleProvider.notifier).state =
                      UserRole.customer,
                ),
                const SizedBox(height: 40),

                PinkButton(
                  label: 'Continue',
                  icon: Icons.arrow_forward,
                  onPressed: selected == null
                      ? null
                      : () => context.push(
                            '/auth',
                            extra: selected == UserRole.craftsman
                                ? 'craftsman'
                                : 'customer',
                          ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String imagePath;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.imagePath,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: selected ? AppColors.pinkSoft : AppColors.surface1,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: selected ? AppColors.pink : AppColors.border,
            width: selected ? 2 : 0.5,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: Image.asset(imagePath,
                  width: 70, height: 70, fit: BoxFit.cover),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.syne(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(description,
                      style: GoogleFonts.dmSans(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.4)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.pink : Colors.transparent,
                border: Border.all(
                  color: selected ? AppColors.pink : AppColors.border2,
                  width: 2,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check, color: Colors.white, size: 12)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}