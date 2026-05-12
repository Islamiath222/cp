import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/providers.dart';

class CraftsmanStep1Services extends ConsumerStatefulWidget {
  const CraftsmanStep1Services({super.key});

  @override
  ConsumerState<CraftsmanStep1Services> createState() =>
      _CraftsmanStep1ServicesState();
}

class _CraftsmanStep1ServicesState
    extends ConsumerState<CraftsmanStep1Services> {
  final List<String> services = [
    'Carpenter',
    'Electrician',
    'Hairstylist',
    'Seamstress',
    'Mechanic',
    'Plumber',
    'Cleaner',
    'Painter',
  ];

  final List<String> selected = [];
  final TextEditingController otherController = TextEditingController();

  bool showOther = false;
  bool loading = false;

  Future<void> saveAndContinue() async {
    if (selected.isEmpty && otherController.text.trim().isEmpty) return;

    setState(() => loading = true);

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final firestore = ref.read(firestoreServiceProvider);

    final allServices = [...selected];

    if (otherController.text.trim().isNotEmpty) {
      allServices.add(otherController.text.trim());
    }

    await firestore.updateUser(uid, {
      'services': allServices,
    });

    if (!mounted) return;

    context.push('/craftsman/setup'); // ✅ go to Step 2 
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
                "Select Your Services",
                style: GoogleFonts.syne(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Choose what you do",
                style: GoogleFonts.dmSans(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),

              /// SERVICE GRID
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: services.map((service) {
                  final isSelected = selected.contains(service);

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          selected.remove(service);
                        } else {
                          selected.add(service);
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.pinkSoft
                            : AppColors.surface1,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.pink
                              : AppColors.border,
                        ),
                      ),
                      child: Text(
                        service,
                        style: GoogleFonts.dmSans(
                          color: isSelected
                              ? AppColors.pink
                              : AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              /// OTHER OPTION
              GestureDetector(
                onTap: () => setState(() => showOther = !showOther),
                child: Row(
                  children: [
                    const Icon(Icons.add, color: AppColors.pink),
                    const SizedBox(width: 6),
                    Text("Other",
                        style: GoogleFonts.dmSans(
                            color: AppColors.pink)),
                  ],
                ),
              ),

              if (showOther) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: otherController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Enter your service",
                    hintStyle:
                        TextStyle(color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.surface1,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],

              const Spacer(),

              /// CONTINUE BUTTON
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : saveAndContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.pink,
                    padding:
                        const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(12),
                    ),
                  ),
                  child: loading
                      ? const CircularProgressIndicator(
                          color: Colors.white)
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
}