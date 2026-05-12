import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:firebase_auth/firebase_auth.dart';

import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../core/services/providers.dart';

/// ─────────────────────────────────────────────────────────────
/// ACCRA AREAS (ADDED ✅)
/// ─────────────────────────────────────────────────────────────
const List<String> accraAreas = [
  'Accra Central',
  'Osu',
  'Tema',
  'Madina',
  'East Legon',
  'Labone',
  'Cantonments',
  'Adabraka',
  'Dansoman',
  'Achimota',
  'Spintex',
  'Airport Residential',
  'Dzorwulu',
  'North Kaneshie',
  'Labadi',
  'Teshie',
  'Legon',
  'Haatso',
  'Dome',
  'Weija',
];

/// ─────────────────────────────────────────────────────────────
/// LOCATION SCREEN
/// ─────────────────────────────────────────────────────────────
class LocationSetupScreen extends ConsumerStatefulWidget {
  const LocationSetupScreen({super.key});

  @override
  ConsumerState<LocationSetupScreen> createState() =>
      _LocationSetupScreenState();
}

class _LocationSetupScreenState extends ConsumerState<LocationSetupScreen> {
  final List<String> _selected = [];
  String _query = '';
  bool _loading = false;

  static const int _maxSelections = 3;

  List<String> get _filtered => accraAreas
      .where((a) => a.toLowerCase().contains(_query.toLowerCase()))
      .toList();

  Future<void> _confirm() async {
    if (_selected.isEmpty) return;

    setState(() => _loading = true);

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        context.go('/role');
        return;
      }

      final svc = ref.read(firestoreServiceProvider);

      await svc.updateUser(uid, {
        'serviceAreas': _selected,
        'locationName': _selected.first,
        'onboardingStep': 3,
      });

      final user = await svc.getUser(uid);
      if (!mounted) return;

      if (user?.role == UserRole.craftsman) {
        context.go('/craftsman');
      } else {
        context.go('/customer');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: Column(
          children: [
            /// ───────── HEADER ─────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back,
                        color: Colors.white70),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    "Set your location",
                    style: GoogleFonts.syne(
                      color: AppColors.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    "Choose up to 3 areas where you work",
                    style: GoogleFonts.dmSans(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// SEARCH
                  TextField(
                    onChanged: (v) => setState(() => _query = v),
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Search area...",
                      hintStyle:
                          TextStyle(color: AppColors.textSecondary),
                      prefixIcon: const Icon(Icons.search,
                          color: Colors.white70),
                      filled: true,
                      fillColor: AppColors.surface1,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  /// SELECTED CHIPS
                  if (_selected.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _selected.map(_chip).toList(),
                    ),

                  const SizedBox(height: 8),

                  /// COUNTER
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      "${_selected.length}/$_maxSelections selected",
                      style: GoogleFonts.dmSans(
                        color: _selected.length == _maxSelections
                            ? AppColors.pink
                            : AppColors.textTertiary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            /// ───────── LIST ─────────
            Expanded(
              child: _filtered.isEmpty
                  ? Center(
                      child: Text(
                        "No areas found",
                        style: GoogleFonts.dmSans(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _filtered.length,
                      itemBuilder: (_, i) {
                        final area = _filtered[i];
                        final isSelected = _selected.contains(area);

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                _selected.remove(area);
                              } else if (_selected.length < _maxSelections) {
                                _selected.add(area);
                              }
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.pinkSoft
                                  : AppColors.surface1,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.pink
                                    : AppColors.border,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isSelected
                                      ? Icons.check_circle
                                      : Icons.location_on_outlined,
                                  color: isSelected
                                      ? AppColors.pink
                                      : Colors.white70,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    area,
                                    style: GoogleFonts.dmSans(
                                      color: isSelected
                                          ? AppColors.pink
                                          : Colors.white,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

            /// ───────── BUTTON ─────────
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selected.isEmpty ? null : _confirm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selected.isEmpty
                        ? AppColors.surface2
                        : AppColors.pink,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _loading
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
            ),
          ],
        ),
      ),
    );
  }

  /// ───────── CHIP ─────────
  Widget _chip(String text) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.pinkSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text,
              style: const TextStyle(color: AppColors.pink)),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: () =>
                setState(() => _selected.remove(text)),
            child: const Icon(Icons.close,
                size: 14, color: AppColors.pink),
          )
        ],
      ),
    );
  }
}