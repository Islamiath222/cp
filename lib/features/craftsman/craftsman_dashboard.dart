// =============================================================
//  CraftPro — Craftsman Dashboard (FULL — updated)
//  File: lib/screens/craftsman/craftsman_dashboard.dart
// =============================================================

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../core/services/providers.dart';
import '../../core/widgets/shared_widgets.dart';
import '../../features/craftsman/create_post_page.dart';

// =============================================================
//  MAIN DASHBOARD SHELL
// =============================================================
class CraftsmanDashboard extends ConsumerStatefulWidget {
  const CraftsmanDashboard({super.key});

  @override
  ConsumerState<CraftsmanDashboard> createState() => _DashboardState();
}

class _DashboardState extends ConsumerState<CraftsmanDashboard> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: const _CraftsmanHome(),
    );
  }
}

// =============================================================
//  HOME BODY
// =============================================================
class _CraftsmanHome extends ConsumerWidget {
  const _CraftsmanHome();

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.asData?.value;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // ── Top bar ────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Text('CraftPro',
                      style: GoogleFonts.dancingScript(
                          color: AppColors.pink,
                          fontSize: 26,
                          fontWeight: FontWeight.w700)),
                  const Spacer(),
                  // Notifications bell
                  GestureDetector(
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(
                            builder: (_) => const _NotificationsPage())),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.surface1,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: AppColors.border, width: 0.5),
                          ),
                          child: const Icon(Icons.notifications_outlined,
                              color: AppColors.textPrimary, size: 18),
                        ),
                        Positioned(
                          top: -3,
                          right: -3,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: const BoxDecoration(
                                color: AppColors.pink,
                                shape: BoxShape.circle),
                            child: Center(
                              child: Text('3',
                                  style: GoogleFonts.dmSans(
                                      color: Colors.white,
                                      fontSize: 8,
                                      fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Burger menu
                  GestureDetector(
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(
                            builder: (_) => const _SettingsPage())),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.surface1,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: AppColors.border, width: 0.5),
                          ),
                          child: const Icon(Icons.menu,
                              color: AppColors.textPrimary, size: 18),
                        ),
                        const SizedBox(height: 3),
                        Text('Menu',
                            style: GoogleFonts.dmSans(
                                color: AppColors.textTertiary, fontSize: 9)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Greeting ───────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_greeting(),
                      style: GoogleFonts.dmSans(
                          color: AppColors.textSecondary, fontSize: 12)),
                  const SizedBox(height: 2),
                  RichText(
                    text: TextSpan(
                      style: GoogleFonts.syne(
                          fontSize: 22, fontWeight: FontWeight.w800),
                      children: [
                        TextSpan(
                          text: userAsync.when(
                            data: (u) =>
                                u?.name?.split(' ').first ?? 'Craftsman',
                            loading: () => '',
                            error: (_, __) => 'Craftsman',
                          ),
                          style: const TextStyle(color: AppColors.pink),
                        ),
                        const TextSpan(
                          text: ' 👋',
                          style: TextStyle(color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () => context.push('/location'),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on_outlined,
                            color: AppColors.pink, size: 11),
                        const SizedBox(width: 5),
                        Text(
                          user?.locationName ?? 'Circle, Accra',
                          style: GoogleFonts.dmSans(
                              color: AppColors.textSecondary, fontSize: 12),
                        ),
                        const SizedBox(width: 5),
                        const Icon(Icons.edit_outlined,
                            color: AppColors.pink, size: 9),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── 2×2 Illustrated Action Grid ────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _IllustratedCard(
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(
                                  builder: (_) => const _ProfilePage())),
                          title: 'My Profile',
                          subtitle: 'Improve portfolio',
                          bgColor: AppColors.surface1,
                          accentColor: AppColors.pink,
                          illustration: _ProfileIllustration(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _IllustratedCard(
                          // ── NOW USES THE NEW CreatePostPage ──
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(
                                  builder: (_) => const CreatePostPage())),
                          title: 'Create a Post',
                          subtitle: 'Attract customers',
                          bgColor: AppColors.pink,
                          accentColor: Colors.white,
                          isPrimary: true,
                          illustration: _PostIllustration(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _IllustratedCard(
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(
                                  builder: (_) => const _MessagesPage())),
                          title: 'Messages',
                          subtitle: 'Contact customers',
                          bgColor: AppColors.surface1,
                          accentColor: AppColors.pink,
                          badge: '3',
                          illustration: _MessagesIllustration(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _IllustratedCard(
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(
                                  builder: (_) => const _CustomersPage())),
                          title: 'My Customers',
                          subtitle: 'Approve requests',
                          bgColor: AppColors.surface1,
                          accentColor: AppColors.amber,
                          badge: '2',
                          badgeColor: AppColors.amber,
                          illustration: _CustomersIllustration(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ── Recent Activity ─────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  children: [
                    Text('Recent Activity',
                        style: GoogleFonts.syne(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Text('See all',
                        style: GoogleFonts.dmSans(
                            color: AppColors.pink, fontSize: 11)),
                  ],
                ),
                const SizedBox(height: 12),
                _ActivityItem(
                    icon: Icons.calendar_today_outlined,
                    iconColor: AppColors.green,
                    title: 'New booking — Abena Frempong',
                    subtitle: 'Electrical wiring · GH₵ 280',
                    time: '10:22 AM'),
                _ActivityItem(
                    icon: Icons.chat_bubble_outline,
                    iconColor: AppColors.pink,
                    title: 'Message — Yaw Darko',
                    subtitle: 'Is the fan fixed now?',
                    time: 'Yesterday'),
                _ActivityItem(
                    icon: Icons.payments_outlined,
                    iconColor: AppColors.amber,
                    title: 'Payment received',
                    subtitle: 'GH₵ 340 from Ama Sarpong',
                    time: 'Mon'),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
//  ILLUSTRATED CARD
// =============================================================
class _IllustratedCard extends StatelessWidget {
  final VoidCallback onTap;
  final String title;
  final String subtitle;
  final Color bgColor;
  final Color accentColor;
  final bool isPrimary;
  final String? badge;
  final Color? badgeColor;
  final Widget illustration;

  const _IllustratedCard({
    required this.onTap,
    required this.title,
    required this.subtitle,
    required this.bgColor,
    required this.accentColor,
    this.isPrimary = false,
    this.badge,
    this.badgeColor,
    required this.illustration,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 160,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isPrimary ? Colors.transparent : AppColors.border,
            width: 0.5,
          ),
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                      color: AppColors.pink.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8))
                ]
              : null,
        ),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(right: -10, top: -10, child: illustration),
            if (badge != null)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeColor ?? AppColors.pink,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Text(badge!,
                      style: GoogleFonts.dmSans(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700)),
                ),
              ),
            Positioned(
              left: 14,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.syne(
                          color: isPrimary
                              ? Colors.white
                              : AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: GoogleFonts.dmSans(
                          color: isPrimary
                              ? Colors.white70
                              : AppColors.textSecondary,
                          fontSize: 10)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================
//  ILLUSTRATIONS (pure Flutter CustomPainter — no assets needed)
// =============================================================
class _ProfileIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      SizedBox(width: 110, height: 110,
          child: CustomPaint(painter: _ProfilePainter()));
}

class _ProfilePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(Offset(size.width * 0.6, size.height * 0.4),
        size.width * 0.42, Paint()..color = AppColors.pink.withValues(alpha: 0.15));
    canvas.drawCircle(Offset(size.width * 0.55, size.height * 0.35),
        size.width * 0.18, Paint()..color = AppColors.pink.withValues(alpha: 0.6));
    canvas.drawArc(
      Rect.fromCenter(
          center: Offset(size.width * 0.55, size.height * 0.72),
          width: size.width * 0.44, height: size.width * 0.3),
      3.14, 3.14, true,
      Paint()..color = AppColors.pink.withValues(alpha: 0.6),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PostIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      SizedBox(width: 110, height: 110,
          child: CustomPaint(painter: _PostPainter()));
}

class _PostPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(Offset(size.width * 0.65, size.height * 0.4),
        size.width * 0.38, Paint()..color = Colors.white.withValues(alpha: 0.12));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset(size.width * 0.6, size.height * 0.42),
              width: 42, height: 30),
          const Radius.circular(7)),
      Paint()..color = Colors.white.withValues(alpha: 0.25),
    );
    canvas.drawCircle(Offset(size.width * 0.6, size.height * 0.42),
        9, Paint()..color = Colors.white.withValues(alpha: 0.18));
    canvas.drawCircle(Offset(size.width * 0.6, size.height * 0.42),
        5, Paint()..color = Colors.white.withValues(alpha: 0.35));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MessagesIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      SizedBox(width: 110, height: 110,
          child: CustomPaint(painter: _MessagesPainter()));
}

class _MessagesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * 0.25, size.height * 0.15,
              size.width * 0.6, size.height * 0.28),
          const Radius.circular(14)),
      Paint()..color = AppColors.pink.withValues(alpha: 0.6),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * 0.1, size.height * 0.48,
              size.width * 0.5, size.height * 0.22),
          const Radius.circular(12)),
      Paint()..color = AppColors.pink.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CustomersIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      SizedBox(width: 110, height: 110,
          child: CustomPaint(painter: _CustomersPainter()));
}

class _CustomersPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(Offset(size.width * 0.62, size.height * 0.45),
        size.width * 0.4, Paint()..color = AppColors.amber.withValues(alpha: 0.15));
    _drawPerson(canvas, Offset(size.width * 0.38, size.height * 0.45),
        AppColors.amber.withValues(alpha: 0.5), 0.8);
    _drawPerson(canvas, Offset(size.width * 0.62, size.height * 0.42),
        AppColors.amber.withValues(alpha: 0.75), 1.0);
    canvas.drawCircle(Offset(size.width * 0.78, size.height * 0.25),
        10, Paint()..color = AppColors.green.withValues(alpha: 0.85));
    final p = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(size.width * 0.72, size.height * 0.25)
        ..lineTo(size.width * 0.76, size.height * 0.29)
        ..lineTo(size.width * 0.84, size.height * 0.21),
      p,
    );
  }

  void _drawPerson(Canvas canvas, Offset center, Color color, double scale) {
    final paint = Paint()..color = color;
    canvas.drawCircle(
        Offset(center.dx, center.dy - 20 * scale), 10 * scale, paint);
    canvas.drawArc(
      Rect.fromCenter(
          center: Offset(center.dx, center.dy + 5 * scale),
          width: 22 * scale, height: 18 * scale),
      3.14159, 3.14159, true, paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// =============================================================
//  ACTIVITY ITEM
// =============================================================
class _ActivityItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String time;

  const _ActivityItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.time,
  });

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AppColors.surface1,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Row(
          children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(child: Icon(icon, color: iconColor, size: 15)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.dmSans(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: GoogleFonts.dmSans(
                          color: AppColors.textSecondary, fontSize: 11)),
                ],
              ),
            ),
            Text(time,
                style: GoogleFonts.dmSans(
                    color: AppColors.textTertiary, fontSize: 10)),
          ],
        ),
      );
}

// =============================================================
//  CREATE POST PAGE  (updated — gallery, camera, video support)
// =============================================================

class _MediaItem {
  final XFile file;
  final bool isVideo;
  _MediaItem({required this.file, required this.isVideo});
}

class CreatePostPage extends StatefulWidget {
  const CreatePostPage({super.key});

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final _captionCtrl = TextEditingController();
  final List<_MediaItem> _media = [];
  bool _posting = false;

  // ── Pick multiple images from gallery ──────────────────────
  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final files = await picker.pickMultiImage(imageQuality: 85);
    if (files.isNotEmpty) {
      setState(() {
        for (final f in files) {
          if (_media.length < 10) {
            _media.add(_MediaItem(file: f, isVideo: false));
          }
        }
      });
    }
  }

  // ── Take a photo with the camera ───────────────────────────
  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
        source: ImageSource.camera, imageQuality: 85);
    if (file != null && _media.length < 10) {
      setState(() => _media.add(_MediaItem(file: file, isVideo: false)));
    }
  }

  // ── Pick a video from gallery ───────────────────────────────
  Future<void> _pickVideo() async {
    final picker = ImagePicker();
    final file = await picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 3));
    if (file != null && _media.length < 10) {
      setState(() => _media.add(_MediaItem(file: file, isVideo: true)));
    }
  }

  // ── Record a video with the camera ──────────────────────────
  Future<void> _recordVideo() async {
    final picker = ImagePicker();
    final file = await picker.pickVideo(
        source: ImageSource.camera,
        maxDuration: const Duration(minutes: 3));
    if (file != null && _media.length < 10) {
      setState(() => _media.add(_MediaItem(file: file, isVideo: true)));
    }
  }

  // ── Bottom sheet: choose gallery or camera ──────────────────
  void _showMediaPicker({required bool isVideo}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface1,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36, height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2)),
              ),
              Text(isVideo ? 'Add Video' : 'Add Photos',
                  style: GoogleFonts.syne(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 20),
              _SourceTile(
                icon: isVideo
                    ? Icons.videocam_outlined
                    : Icons.photo_library_outlined,
                label: 'Choose from Gallery',
                onTap: () {
                  Navigator.pop(context);
                  isVideo ? _pickVideo() : _pickImages();
                },
              ),
              const SizedBox(height: 10),
              _SourceTile(
                icon: isVideo
                    ? Icons.play_circle_outline
                    : Icons.camera_alt_outlined,
                label: isVideo ? 'Record Video' : 'Take Photo',
                onTap: () {
                  Navigator.pop(context);
                  isVideo ? _recordVideo() : _takePhoto();
                },
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text('Cancel',
                      style: GoogleFonts.dmSans(
                          color: AppColors.textTertiary, fontSize: 13)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Upload files then save post to Firestore ────────────────
  Future<void> _post() async {
    if (_captionCtrl.text.trim().isEmpty && _media.isEmpty) {
      _snack('Add a caption or media before posting.', isError: true);
      return;
    }
    setState(() => _posting = true);

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) throw Exception('Not signed in');

      // 1. Upload all files to Firebase Storage
      final List<String> uploadedUrls = [];
      final List<bool> videoFlags = [];

      for (final item in _media) {
        final ext = item.isVideo ? 'mp4' : 'jpg';
        final ref = FirebaseStorage.instance.ref(
            'posts/$uid/${DateTime.now().millisecondsSinceEpoch}_${uploadedUrls.length}.$ext');
        await ref.putFile(File(item.file.path));
        uploadedUrls.add(await ref.getDownloadURL());
        videoFlags.add(item.isVideo);
      }

      // 2. Pull craftsman profile data
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      final data = userDoc.data() ?? {};
      final services = data['services'] as List?;

      // 3. Save post document
      await FirebaseFirestore.instance.collection('posts').add({
        'craftsmanId': uid,
        'craftsmanName': data['name'] ?? '',
        'craftsmanSpecialty':
            services?.isNotEmpty == true ? services!.first : '',
        'craftsmanLocation': data['locationName'] ?? '',
        'serviceAreas':
            List<String>.from(data['serviceAreas'] ?? []),
        'imageUrls': uploadedUrls,
        'isVideo': videoFlags,
        'caption': _captionCtrl.text.trim(),
        'likes': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pop(context);
        _snack('Post published! Customers in your area can see it.');
      }
    } catch (e) {
      if (mounted) _snack('Failed to post: $e', isError: true);
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  void _snack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: isError ? Colors.redAccent : AppColors.green,
      content: Text(msg,
          style: GoogleFonts.dmSans(color: Colors.white)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        iconTheme: const IconThemeData(color: AppColors.pink),
        title: Text('Create a Post',
            style: GoogleFonts.syne(
                color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: _posting ? null : _post,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: _posting ? AppColors.surface2 : AppColors.pink,
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: _posting
                      ? null
                      : [
                          BoxShadow(
                              color: AppColors.pink.withValues(alpha: 0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 4))
                        ],
                ),
                child: _posting
                    ? const SizedBox(
                        width: 14, height: 14,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : Text('Post',
                        style: GoogleFonts.syne(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Caption ────────────────────────────────────────
            TextField(
              controller: _captionCtrl,
              maxLines: 4,
              style: GoogleFonts.dmSans(
                  color: AppColors.textPrimary, fontSize: 13),
              decoration: InputDecoration(
                hintText:
                    'Describe your work — materials used, service type, outcome...',
                hintStyle: GoogleFonts.dmSans(
                    color: AppColors.textTertiary, fontSize: 13),
                filled: true,
                fillColor: AppColors.surface1,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: AppColors.border, width: 0.5)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: AppColors.border, width: 0.5)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                        color: AppColors.pink.withValues(alpha: 0.5), width: 1)),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
            const SizedBox(height: 20),

            // ── Picker buttons ─────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showMediaPicker(isVideo: false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      decoration: BoxDecoration(
                        color: AppColors.pinkSoft,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.pink.withValues(alpha: 0.5), width: 1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.image_outlined,
                              color: AppColors.pink, size: 14),
                          const SizedBox(width: 8),
                          Text('Add Photos',
                              style: GoogleFonts.dmSans(
                                  color: AppColors.pink,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showMediaPicker(isVideo: true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      decoration: BoxDecoration(
                        color: AppColors.surface1,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.border, width: 0.5),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.videocam_outlined,
                              color: AppColors.pink, size: 14),
                          const SizedBox(width: 8),
                          Text('Add Video',
                              style: GoogleFonts.dmSans(
                                  color: AppColors.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── File counter + clear ───────────────────────────
            if (_media.isNotEmpty) ...[
              Row(
                children: [
                  Text('${_media.length}/10 files added',
                      style: GoogleFonts.dmSans(
                          color: AppColors.textTertiary, fontSize: 11)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => setState(() => _media.clear()),
                    child: Text('Clear all',
                        style: GoogleFonts.dmSans(
                            color: Colors.redAccent, fontSize: 11)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],

            // ── Media grid preview ─────────────────────────────
            if (_media.isNotEmpty)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: _media.length,
                itemBuilder: (_, i) {
                  final item = _media[i];
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: item.isVideo
                            ? Container(
                                color: AppColors.surface2,
                                child: const Center(
                                  child: Icon(
                                      Icons.play_circle_outline,
                                      color: AppColors.pink, size: 32),
                                ),
                              )
                            : Image.file(File(item.file.path),
                                fit: BoxFit.cover),
                      ),
                      if (item.isVideo)
                        Positioned(
                          bottom: 6, left: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(4)),
                            child: Text('VIDEO',
                                style: GoogleFonts.dmSans(
                                    color: Colors.white, fontSize: 8,
                                    fontWeight: FontWeight.w700)),
                          ),
                        ),
                      Positioned(
                        top: 4, right: 4,
                        child: GestureDetector(
                          onTap: () => setState(() => _media.removeAt(i)),
                          child: Container(
                            width: 22, height: 22,
                            decoration: const BoxDecoration(
                                color: Colors.redAccent,
                                shape: BoxShape.circle),
                            child: const Icon(Icons.close,
                                color: Colors.white, size: 13),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              )
            else
              // ── Empty placeholder ────────────────────────────
              GestureDetector(
                onTap: () => _showMediaPicker(isVideo: false),
                child: Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.surface1,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: AppColors.pink.withValues(alpha: 0.2), width: 1.5),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 52, height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.pinkSoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Center(
                          child: Icon(Icons.photo_library_outlined,
                              color: AppColors.pink, size: 22),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text('Tap to add photos & videos',
                          style: GoogleFonts.dmSans(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      Text('Up to 10 files · JPG, PNG, MP4',
                          style: GoogleFonts.dmSans(
                              color: AppColors.textTertiary, fontSize: 11)),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface1,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border, width: 0.5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      color: AppColors.pink, size: 12),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                        'Visible to customers in your service area',
                        style: GoogleFonts.dmSans(
                            color: AppColors.textTertiary,
                            fontSize: 11,
                            height: 1.4)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Small helper widgets used inside CreatePostPage ────────────

class _SourceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SourceTile(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: AppColors.pinkSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child:
                  Center(child: Icon(icon, color: AppColors.pink, size: 16)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label,
                  style: GoogleFonts.dmSans(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500)),
            ),
            const Icon(Icons.chevron_right,
                color: AppColors.textTertiary, size: 11),
          ],
        ),
      ),
    );
  }
}

// =============================================================
//  CUSTOMER POST FEED PAGE
//  Wire this into your customer-side discover / home screen.
//  e.g. Navigator.push(context, MaterialPageRoute(
//           builder: (_) => const CustomerPostFeedPage()))
// =============================================================

// ── Post data model ────────────────────────────────────────────
class CraftPost {
  final String id;
  final String craftsmanId;
  final String craftsmanName;
  final String craftsmanSpecialty;
  final String craftsmanLocation;
  final List<String> imageUrls;
  final List<bool> isVideo;
  final String caption;
  final int likes;
  final DateTime createdAt;

  const CraftPost({
    required this.id,
    required this.craftsmanId,
    required this.craftsmanName,
    required this.craftsmanSpecialty,
    required this.craftsmanLocation,
    required this.imageUrls,
    required this.isVideo,
    required this.caption,
    required this.likes,
    required this.createdAt,
  });

  factory CraftPost.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    final urls = List<String>.from(d['imageUrls'] ?? []);
    final videos = List<bool>.from(
        d['isVideo'] ?? List.generate(urls.length, (_) => false));
    return CraftPost(
      id: doc.id,
      craftsmanId: d['craftsmanId'] ?? '',
      craftsmanName: d['craftsmanName'] ?? '',
      craftsmanSpecialty: d['craftsmanSpecialty'] ?? '',
      craftsmanLocation: d['craftsmanLocation'] ?? '',
      imageUrls: urls,
      isVideo: videos,
      caption: d['caption'] ?? '',
      likes: (d['likes'] ?? 0) as int,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class CustomerPostFeedPage extends StatelessWidget {
  const CustomerPostFeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        iconTheme: const IconThemeData(color: AppColors.pink),
        title: Text('Discover Craftsmen',
            style: GoogleFonts.syne(
                color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('posts')
            .orderBy('createdAt', descending: true)
            .limit(50)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.pink));
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Error loading posts',
                  style: GoogleFonts.dmSans(
                      color: AppColors.textSecondary)),
            );
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.photo_library_outlined,
                      color: AppColors.textTertiary, size: 40),
                  const SizedBox(height: 16),
                  Text('No posts yet',
                      style: GoogleFonts.syne(
                          color: AppColors.textSecondary, fontSize: 16)),
                  const SizedBox(height: 6),
                  Text('Check back soon!',
                      style: GoogleFonts.dmSans(
                          color: AppColors.textTertiary, fontSize: 13)),
                ],
              ),
            );
          }
          final posts = docs.map(CraftPost.fromFirestore).toList();
          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: posts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _PostCard(post: posts[i]),
          );
        },
      ),
    );
  }
}

// ── Post card ──────────────────────────────────────────────────
class _PostCard extends StatefulWidget {
  final CraftPost post;
  const _PostCard({required this.post});

  @override
  State<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<_PostCard> {
  bool _liked = false;
  late int _likes;
  int _currentImage = 0;

  @override
  void initState() {
    super.initState();
    _likes = widget.post.likes;
  }

  void _toggleLike() {
    setState(() {
      _liked = !_liked;
      _likes += _liked ? 1 : -1;
    });
    // TODO: update Firestore likes with a transaction
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final hasMedia = post.imageUrls.isNotEmpty;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface1,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              children: [
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.surface2,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.pink, width: 1.5),
                  ),
                  child: Center(
                    child: Text(
                        post.craftsmanName.isNotEmpty
                            ? post.craftsmanName[0]
                            : '?',
                        style: GoogleFonts.syne(
                            color: AppColors.pink,
                            fontWeight: FontWeight.w700,
                            fontSize: 16)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(post.craftsmanName,
                          style: GoogleFonts.dmSans(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                      Row(
                        children: [
                          if (post.craftsmanSpecialty.isNotEmpty) ...[
                            Text(post.craftsmanSpecialty,
                                style: GoogleFonts.dmSans(
                                    color: AppColors.pink, fontSize: 10)),
                            Text(' · ',
                                style: GoogleFonts.dmSans(
                                    color: AppColors.textTertiary,
                                    fontSize: 10)),
                          ],
                          const Icon(Icons.location_on_outlined,
                              color: AppColors.textTertiary, size: 9),
                          const SizedBox(width: 3),
                          Text(post.craftsmanLocation,
                              style: GoogleFonts.dmSans(
                                  color: AppColors.textTertiary,
                                  fontSize: 10)),
                        ],
                      ),
                    ],
                  ),
                ),
                Text(_timeAgo(post.createdAt),
                    style: GoogleFonts.dmSans(
                        color: AppColors.textTertiary, fontSize: 10)),
              ],
            ),
          ),

          // ── Media carousel ──────────────────────────────────
          if (hasMedia) ...[
            SizedBox(
              height: 260,
              child: PageView.builder(
                itemCount: post.imageUrls.length,
                onPageChanged: (i) => setState(() => _currentImage = i),
                itemBuilder: (_, i) {
                  final isVid = i < post.isVideo.length && post.isVideo[i];
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: post.imageUrls[i],
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                            color: AppColors.surface2,
                            child: const Center(
                                child: CircularProgressIndicator(
                                    color: AppColors.pink, strokeWidth: 2))),
                        errorWidget: (_, __, ___) => Container(
                            color: AppColors.surface2,
                            child: const Center(
                                child: Icon(
                                    Icons.warning_amber_outlined,
                                    color: AppColors.textTertiary))),
                      ),
                      if (isVid)
                        const Center(
                          child: Icon(Icons.play_circle_outline,
                              color: Colors.white, size: 48),
                        ),
                      // Image counter pill
                      if (post.imageUrls.length > 1)
                        Positioned(
                          bottom: 10, right: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(50)),
                            child: Text(
                                '${i + 1} / ${post.imageUrls.length}',
                                style: GoogleFonts.dmSans(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            // Dots indicator
            if (post.imageUrls.length > 1)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children:
                      List.generate(post.imageUrls.length, (i) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: _currentImage == i ? 16 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _currentImage == i
                            ? AppColors.pink
                            : AppColors.border,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    );
                  }),
                ),
              ),
          ],

          // ── Caption ────────────────────────────────────────
          if (post.caption.isNotEmpty)
            Padding(
              padding:
                  EdgeInsets.fromLTRB(14, hasMedia ? 4 : 0, 14, 0),
              child: Text(post.caption,
                  style: GoogleFonts.dmSans(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      height: 1.5)),
            ),

          // ── Actions row ────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 14, 14),
            child: Row(
              children: [
                // Like
                GestureDetector(
                  onTap: _toggleLike,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: _liked
                          ? AppColors.pink.withValues(alpha: 0.12)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _liked
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: _liked
                              ? AppColors.pink
                              : AppColors.textSecondary,
                          size: 15,
                        ),
                        const SizedBox(width: 6),
                        Text('$_likes',
                            style: GoogleFonts.dmSans(
                                color: _liked
                                    ? AppColors.pink
                                    : AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                // Message
                GestureDetector(
                  onTap: () {
                    // TODO: navigate to chat with this craftsman
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 7),
                    child: Row(
                      children: [
                        const Icon(Icons.chat_bubble_outline,
                            color: AppColors.textSecondary, size: 15),
                        const SizedBox(width: 6),
                        Text('Message',
                            style: GoogleFonts.dmSans(
                                color: AppColors.textSecondary,
                                fontSize: 12)),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                // Book Now
                GestureDetector(
                  onTap: () {
                    // TODO: navigate to booking flow
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.pink,
                      borderRadius: BorderRadius.circular(50),
                      boxShadow: [
                        BoxShadow(
                            color: AppColors.pink.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3))
                      ],
                    ),
                    child: Text('Book Now',
                        style: GoogleFonts.dmSans(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
//  NOTIFICATIONS PAGE
// =============================================================
class _NotificationsPage extends StatefulWidget {
  const _NotificationsPage();

  @override
  State<_NotificationsPage> createState() => _NotificationsPageState();
}

class _NotifItem {
  final String id;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String body;
  final String time;
  final String type;
  bool read;
  bool awaitingConfirmation;
  bool confirmed;

  _NotifItem({
    required this.id,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.body,
    required this.time,
    required this.type,
    this.read = false,
    this.awaitingConfirmation = false,
    this.confirmed = false,
  });
}

class _NotificationsPageState extends State<_NotificationsPage> {
  final List<_NotifItem> _notifs = [
    _NotifItem(
      id: '1',
      icon: Icons.payments_outlined,
      iconColor: AppColors.green,
      title: 'Payment received — GH₵ 340',
      body: 'Ama Sarpong paid for Outdoor Lighting. Tap to confirm receipt.',
      time: 'Just now',
      type: 'payment',
      awaitingConfirmation: true,
    ),
    _NotifItem(
      id: '2',
      icon: Icons.person_add_outlined,
      iconColor: AppColors.pink,
      title: 'New customer request',
      body: 'Akua Mensah wants to book you for Electrical Wiring.',
      time: '5 min ago',
      type: 'customer',
    ),
    _NotifItem(
      id: '3',
      icon: Icons.payments_outlined,
      iconColor: AppColors.green,
      title: 'Payment received — GH₵ 150',
      body: 'Yaw Darko paid for Fan Installation.',
      time: '1 hr ago',
      type: 'payment',
      awaitingConfirmation: true,
    ),
    _NotifItem(
      id: '4',
      icon: Icons.chat_bubble_outline,
      iconColor: AppColors.pink,
      title: 'New message from Abena',
      body: 'Thanks, when can you come?',
      time: 'Yesterday',
      type: 'message',
      read: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final unread = _notifs.where((n) => !n.read).length;
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        iconTheme: const IconThemeData(color: AppColors.pink),
        title: Text('Notifications',
            style: GoogleFonts.syne(
                color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: () => setState(() {
                for (final n in _notifs) {
                  n.read = true;
                }
              }),
              child: Text('Mark all read',
                  style: GoogleFonts.dmSans(
                      color: AppColors.pink, fontSize: 11)),
            ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _notifs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (_, i) {
          final n = _notifs[i];
          return GestureDetector(
            onTap: () => setState(() => n.read = true),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: n.read ? AppColors.surface1 : AppColors.surface2,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: n.read
                      ? AppColors.border
                      : AppColors.pink.withValues(alpha: 0.3),
                  width: n.read ? 0.5 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: n.iconColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Center(
                            child: Icon(n.icon,
                                color: n.iconColor, size: 16)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(n.title,
                                      style: GoogleFonts.dmSans(
                                          color: AppColors.textPrimary,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600)),
                                ),
                                if (!n.read)
                                  Container(
                                    width: 7, height: 7,
                                    decoration: const BoxDecoration(
                                        color: AppColors.pink,
                                        shape: BoxShape.circle),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(n.body,
                                style: GoogleFonts.dmSans(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
                                    height: 1.4)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 52),
                    child: Text(n.time,
                        style: GoogleFonts.dmSans(
                            color: AppColors.textTertiary, fontSize: 10)),
                  ),
                  if (n.type == 'payment' &&
                      n.awaitingConfirmation &&
                      !n.confirmed) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const SizedBox(width: 52),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() {
                              n.confirmed = true;
                              n.awaitingConfirmation = false;
                              n.read = true;
                              // TODO: update Firestore payment doc
                            }),
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: AppColors.green.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color:
                                        AppColors.green.withValues(alpha: 0.4),
                                    width: 0.5),
                              ),
                              child: Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.check,
                                        color: AppColors.green, size: 12),
                                    const SizedBox(width: 6),
                                    Text('Confirm receipt',
                                        style: GoogleFonts.dmSans(
                                            color: AppColors.green,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (n.confirmed) ...[
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.only(left: 52),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline,
                              color: AppColors.green, size: 12),
                          const SizedBox(width: 6),
                          Text('Receipt confirmed',
                              style: GoogleFonts.dmSans(
                                  color: AppColors.green,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// =============================================================
//  MESSAGES PAGE
// =============================================================
class _MessagesPage extends StatelessWidget {
  const _MessagesPage();

  static const _convos = [
    _ConvoData('Abena Frempong', 'Thanks, when can you come?', '10:22 AM', 2),
    _ConvoData('Yaw Darko', 'Is the fan fixed now?', 'Yesterday', 0),
    _ConvoData('Ama Sarpong', 'Please send receipt.', 'Mon', 1),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        iconTheme: const IconThemeData(color: AppColors.pink),
        title: Text('Messages',
            style: GoogleFonts.syne(
                color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _convos.length,
        separatorBuilder: (_, __) =>
            Divider(color: AppColors.border, height: 0.5, thickness: 0.5),
        itemBuilder: (_, i) {
          final c = _convos[i];
          return ListTile(
            tileColor: AppColors.surface1,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.surface2,
              child: Text(c.name[0],
                  style: GoogleFonts.syne(
                      color: AppColors.pink,
                      fontWeight: FontWeight.w700,
                      fontSize: 16)),
            ),
            title: Text(c.name,
                style: GoogleFonts.dmSans(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
            subtitle: Text(c.lastMessage,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.dmSans(
                    color: AppColors.textSecondary, fontSize: 11)),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(c.time,
                    style: GoogleFonts.dmSans(
                        color: AppColors.textTertiary, fontSize: 10)),
                if (c.unread > 0) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                        color: AppColors.pink,
                        borderRadius: BorderRadius.circular(50)),
                    child: Text('${c.unread}',
                        style: GoogleFonts.dmSans(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ],
            ),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(
                    builder: (_) => _ChatPage(customerName: c.name))),
          );
        },
      ),
    );
  }
}

class _ConvoData {
  final String name;
  final String lastMessage;
  final String time;
  final int unread;
  const _ConvoData(this.name, this.lastMessage, this.time, this.unread);
}

class _ChatPage extends StatefulWidget {
  final String customerName;
  const _ChatPage({required this.customerName});

  @override
  State<_ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<_ChatPage> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();

  final List<_Msg> _messages = [
    const _Msg('Hi, when are you available?', false, '10:00 AM'),
    const _Msg('Tomorrow morning works for me.', true, '10:05 AM'),
    const _Msg('Thanks, when can you come?', false, '10:22 AM'),
  ];

  void _send() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_Msg(text, true, _timeNow()));
      _ctrl.clear();
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut);
      }
    });
  }

  String _timeNow() {
    final now = DateTime.now();
    return '${now.hour}:${now.minute.toString().padLeft(2, '0')} '
        '${now.hour < 12 ? 'AM' : 'PM'}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        iconTheme: const IconThemeData(color: AppColors.pink),
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.surface2,
              child: Text(widget.customerName[0],
                  style: GoogleFonts.syne(
                      color: AppColors.pink, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 10),
            Text(widget.customerName,
                style: GoogleFonts.syne(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];
                return Align(
                  alignment:
                      m.isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    constraints: BoxConstraints(
                        maxWidth:
                            MediaQuery.of(context).size.width * 0.72),
                    decoration: BoxDecoration(
                      color: m.isMe ? AppColors.pink : AppColors.surface2,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: m.isMe
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        Text(m.text,
                            style: GoogleFonts.dmSans(
                                color: m.isMe
                                    ? Colors.white
                                    : AppColors.textPrimary,
                                fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(m.time,
                            style: GoogleFonts.dmSans(
                                color: m.isMe
                                    ? Colors.white60
                                    : AppColors.textTertiary,
                                fontSize: 9)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            color: AppColors.surface1,
            padding: EdgeInsets.only(
              left: 16, right: 8, top: 10,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    style: GoogleFonts.dmSans(
                        color: AppColors.textPrimary, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      hintStyle: GoogleFonts.dmSans(
                          color: AppColors.textTertiary, fontSize: 13),
                      filled: true,
                      fillColor: AppColors.surface2,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(50),
                          borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _send,
                  child: Container(
                    width: 42, height: 42,
                    decoration: const BoxDecoration(
                        color: AppColors.pink, shape: BoxShape.circle),
                    child: const Icon(Icons.send,
                        color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Msg {
  final String text;
  final bool isMe;
  final String time;
  const _Msg(this.text, this.isMe, this.time);
}

// =============================================================
//  MY CUSTOMERS PAGE
// =============================================================
class _CustomersPage extends StatefulWidget {
  const _CustomersPage();

  @override
  State<_CustomersPage> createState() => _CustomersPageState();
}

class _CustomerRequest {
  final String name;
  final String service;
  final String time;
  String status;
  _CustomerRequest(this.name, this.service, this.time,
      {this.status = 'pending'});
}

class _CustomersPageState extends State<_CustomersPage> {
  final _requests = [
    _CustomerRequest('Akua Mensah', 'Electrical wiring', 'Just now'),
    _CustomerRequest('Kofi Boateng', 'Fan installation', '5 min ago'),
    _CustomerRequest('Esi Adu', 'Outdoor lighting', '1 hr ago',
        status: 'approved'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        iconTheme: const IconThemeData(color: AppColors.pink),
        title: Text('My Customers',
            style: GoogleFonts.syne(
                color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _requests.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final r = _requests[i];
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface1,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border, width: 0.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.surface2,
                      child: Text(r.name[0],
                          style: GoogleFonts.syne(
                              color: AppColors.pink,
                              fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.name,
                              style: GoogleFonts.dmSans(
                                  color: AppColors.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                          Text('${r.service} · ${r.time}',
                              style: GoogleFonts.dmSans(
                                  color: AppColors.textSecondary,
                                  fontSize: 11)),
                        ],
                      ),
                    ),
                    _StatusBadge(status: r.status),
                  ],
                ),
                if (r.status == 'pending') ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => r.status = 'declined'),
                          child: Container(
                            padding:
                                const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.redAccent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: Colors.redAccent.withValues(alpha: 0.3),
                                  width: 0.5),
                            ),
                            child: Center(
                              child: Text('Decline',
                                  style: GoogleFonts.dmSans(
                                      color: Colors.redAccent,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => r.status = 'approved'),
                          child: Container(
                            padding:
                                const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.green.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: AppColors.green.withValues(alpha: 0.3),
                                  width: 0.5),
                            ),
                            child: Center(
                              child: Text('Approve',
                                  style: GoogleFonts.dmSans(
                                      color: AppColors.green,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (status) {
      case 'approved':
        color = AppColors.green;
        label = 'Approved';
        break;
      case 'declined':
        color = Colors.redAccent;
        label = 'Declined';
        break;
      default:
        color = AppColors.amber;
        label = 'Pending';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Text(label,
          style: GoogleFonts.dmSans(
              color: color, fontSize: 10, fontWeight: FontWeight.w700)),
    );
  }
}

// =============================================================
//  MY PROFILE PAGE
// =============================================================
class _ProfilePage extends ConsumerStatefulWidget {
  const _ProfilePage();

  @override
  ConsumerState<_ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<_ProfilePage> {
  final _nameCtrl = TextEditingController(text: 'Kwame Asante');
  final _phoneCtrl = TextEditingController(text: '+233 24 000 0000');
  final _bioCtrl = TextEditingController(
      text: 'Certified electrician with 8 years experience in Accra.');
  bool _editing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        iconTheme: const IconThemeData(color: AppColors.pink),
        title: Text('My Portfolio',
            style: GoogleFonts.syne(
                color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        actions: [
          TextButton(
            onPressed: () => setState(() => _editing = !_editing),
            child: Text(_editing ? 'Done' : 'Edit',
                style: GoogleFonts.dmSans(
                    color: AppColors.pink, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 90, height: 90,
                  decoration: BoxDecoration(
                    color: AppColors.surface2,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.pink, width: 2),
                  ),
                  child: const Icon(Icons.person,
                      color: AppColors.textSecondary, size: 44),
                ),
                if (_editing)
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                          color: AppColors.pink, shape: BoxShape.circle),
                      child: const Icon(Icons.camera_alt_outlined,
                          color: Colors.white, size: 12),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            _ProfileField(
                label: 'Full Name',
                controller: _nameCtrl,
                icon: Icons.person_outline,
                enabled: _editing),
            const SizedBox(height: 12),
            _ProfileField(
                label: 'Phone Number',
                controller: _phoneCtrl,
                icon: Icons.phone_outlined,
                enabled: _editing,
                keyboardType: TextInputType.phone),
            const SizedBox(height: 12),
            _ProfileField(
                label: 'Bio',
                controller: _bioCtrl,
                icon: Icons.info_outline,
                enabled: _editing,
                maxLines: 3),
            const SizedBox(height: 24),
            SectionHeader(
                title: 'Portfolio Photos',
                action: _editing ? '+ Upload' : null),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                ...List.generate(
                    3,
                    (_) => Container(
                          decoration: BoxDecoration(
                            color: AppColors.surface2,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: AppColors.border, width: 0.5),
                          ),
                          child: const Center(
                              child: Icon(Icons.image,
                                  color: AppColors.textTertiary, size: 24)),
                        )),
                if (_editing)
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface1,
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: AppColors.border2, width: 1.5),
                    ),
                    child: const Center(
                        child: Icon(Icons.add,
                            color: AppColors.pink, size: 18)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================
//  SETTINGS PAGE
// =============================================================
class _SettingsPage extends ConsumerStatefulWidget {
  const _SettingsPage();

  @override
  ConsumerState<_SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<_SettingsPage> {
  bool _notifPayments = true;
  bool _notifCustomers = true;
  bool _notifMessages = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        iconTheme: const IconThemeData(color: AppColors.pink),
        title: Text('Menu',
            style: GoogleFonts.syne(
                color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: AppColors.surface1,
              child: Row(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: 60, height: 60,
                        decoration: BoxDecoration(
                          color: AppColors.surface2,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.pink, width: 2),
                        ),
                        child: const Icon(Icons.person,
                            color: AppColors.textSecondary, size: 30),
                      ),
                      GestureDetector(
                        onTap: () {},
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                              color: AppColors.pink, shape: BoxShape.circle),
                          child: const Icon(Icons.camera_alt_outlined,
                              color: Colors.white, size: 10),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Kwame Asante',
                            style: GoogleFonts.syne(
                                color: AppColors.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text('Electrician · Circle, Accra',
                            style: GoogleFonts.dmSans(
                                color: AppColors.textSecondary,
                                fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _SettingsSection(title: 'Account', children: [
              _SettingsTile(
                icon: Icons.manage_accounts_outlined,
                label: 'Edit My Account',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) => const _EditAccountPage())),
              ),
              _SettingsTile(
                icon: Icons.location_on_outlined,
                label: 'My Location',
                onTap: () => context.push('/location'),
              ),
            ]),
            _SettingsSection(title: 'Notifications', children: [
              _SettingsTile(
                icon: Icons.notifications_outlined,
                label: 'View All Notifications',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) => const _NotificationsPage())),
              ),
              _SettingsToggle(
                icon: Icons.payments_outlined,
                label: 'Payment Alerts',
                value: _notifPayments,
                onChanged: (v) => setState(() => _notifPayments = v),
              ),
              _SettingsToggle(
                icon: Icons.group_outlined,
                label: 'New Customer Requests',
                value: _notifCustomers,
                onChanged: (v) => setState(() => _notifCustomers = v),
              ),
              _SettingsToggle(
                icon: Icons.chat_bubble_outline,
                label: 'Messages',
                value: _notifMessages,
                onChanged: (v) => setState(() => _notifMessages = v),
              ),
            ]),
            _SettingsSection(title: 'Payments', children: [
              _SettingsTile(
                icon: Icons.history,
                label: 'Payment History',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) => const _PaymentHistoryPage())),
              ),
              _SettingsTile(
                icon: Icons.account_balance_outlined,
                label: 'Connect Bank Account',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) => const _ConnectPaymentPage())),
              ),
              _SettingsTile(
                icon: Icons.phone_android_outlined,
                label: 'Connect Mobile Money',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) => const _ConnectPaymentPage())),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.logout,
                      color: Colors.redAccent, size: 14),
                  label: Text('Sign Out',
                      style: GoogleFonts.dmSans(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.redAccent),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    // FirebaseAuth.instance.signOut();
                    // context.go('/role');
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text(title,
                style: GoogleFonts.dmSans(
                    color: AppColors.textTertiary,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.1)),
          ),
          Container(
              color: AppColors.surface1,
              child: Column(children: children)),
        ],
      );
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SettingsTile(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => ListTile(
        tileColor: AppColors.surface1,
        leading: Icon(icon, color: AppColors.pink, size: 15),
        title: Text(label,
            style: GoogleFonts.dmSans(
                color: AppColors.textPrimary, fontSize: 13)),
        trailing: const Icon(Icons.chevron_right,
            color: AppColors.textTertiary, size: 11),
        onTap: onTap,
      );
}

class _SettingsToggle extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SettingsToggle(
      {required this.icon,
      required this.label,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) => ListTile(
        tileColor: AppColors.surface1,
        leading: Icon(icon, color: AppColors.pink, size: 15),
        title: Text(label,
            style: GoogleFonts.dmSans(
                color: AppColors.textPrimary, fontSize: 13)),
        trailing: Switch(
            value: value, onChanged: onChanged, activeColor: AppColors.pink),
      );
}

// =============================================================
//  EDIT ACCOUNT PAGE
// =============================================================
class _EditAccountPage extends StatefulWidget {
  const _EditAccountPage();

  @override
  State<_EditAccountPage> createState() => _EditAccountPageState();
}

class _EditAccountPageState extends State<_EditAccountPage> {
  final _nameCtrl = TextEditingController(text: 'Kwame Asante');
  final _emailCtrl = TextEditingController(text: 'kwame@example.com');
  final _phoneCtrl = TextEditingController(text: '+233 24 000 0000');
  final _bioCtrl = TextEditingController(
      text: 'Certified electrician with 8 years experience in Accra.');
  DateTime? _birthday;
  bool _homeService = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        iconTheme: const IconThemeData(color: AppColors.pink),
        title: Text('Edit My Account',
            style: GoogleFonts.syne(
                color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Save',
                style: GoogleFonts.syne(
                    color: AppColors.pink, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 90, height: 90,
                  decoration: BoxDecoration(
                    color: AppColors.surface2,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.pink, width: 2),
                  ),
                  child: const Icon(Icons.person,
                      color: AppColors.textSecondary, size: 44),
                ),
                GestureDetector(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                        color: AppColors.pink, shape: BoxShape.circle),
                    child: const Icon(Icons.camera_alt_outlined,
                        color: Colors.white, size: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _ProfileField(
                label: 'Full Name',
                controller: _nameCtrl,
                icon: Icons.person_outline,
                enabled: true),
            const SizedBox(height: 12),
            _ProfileField(
                label: 'Email',
                controller: _emailCtrl,
                icon: Icons.email_outlined,
                enabled: true,
                keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 12),
            _ProfileField(
                label: 'Phone Number',
                controller: _phoneCtrl,
                icon: Icons.phone_outlined,
                enabled: true,
                keyboardType: TextInputType.phone),
            const SizedBox(height: 12),
            _ProfileField(
                label: 'Bio',
                controller: _bioCtrl,
                icon: Icons.info_outline,
                enabled: true,
                maxLines: 3),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _birthday ?? DateTime(1995),
                  firstDate: DateTime(1940),
                  lastDate: DateTime.now(),
                  builder: (ctx, child) => Theme(
                    data: ThemeData.dark().copyWith(
                        colorScheme: const ColorScheme.dark(
                            primary: AppColors.pink)),
                    child: child!,
                  ),
                );
                if (picked != null) setState(() => _birthday = picked);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.surface1,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.cake_outlined,
                        color: AppColors.pink, size: 14),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _birthday == null
                            ? 'Add your birthday'
                            : '${_birthday!.day}/${_birthday!.month}/${_birthday!.year}',
                        style: GoogleFonts.dmSans(
                            color: _birthday == null
                                ? AppColors.textTertiary
                                : AppColors.textPrimary,
                            fontSize: 13),
                      ),
                    ),
                    const Icon(Icons.chevron_right,
                        color: AppColors.textTertiary, size: 11),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surface1,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 0.5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.home_outlined,
                      color: AppColors.pink, size: 14),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Text('Home service available',
                          style: GoogleFonts.dmSans(
                              color: AppColors.textPrimary, fontSize: 13))),
                  Switch(
                    value: _homeService,
                    onChanged: (v) => setState(() => _homeService = v),
                    activeColor: AppColors.pink,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    backgroundColor: AppColors.surface1,
                    title: Text('Delete account?',
                        style: GoogleFonts.syne(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700)),
                    content: Text(
                        'This will permanently delete your account and data.',
                        style: GoogleFonts.dmSans(
                            color: AppColors.textSecondary, fontSize: 13)),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text('Cancel',
                              style:
                                  GoogleFonts.dmSans(color: AppColors.pink))),
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text('Delete',
                              style: GoogleFonts.dmSans(
                                  color: Colors.redAccent))),
                    ],
                  ),
                ),
                child: Text('Delete Account',
                    style: GoogleFonts.dmSans(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================
//  PAYMENT HISTORY PAGE
// =============================================================
class _PaymentHistoryPage extends StatelessWidget {
  const _PaymentHistoryPage();

  static const _payments = [
    ('Ama Sarpong', 'GH₵ 340', 'Apr 2, 2026', 'completed'),
    ('Yaw Darko', 'GH₵ 150', 'Mar 28, 2026', 'completed'),
    ('Abena Frempong', 'GH₵ 280', 'Mar 20, 2026', 'pending'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        iconTheme: const IconThemeData(color: AppColors.pink),
        title: Text('Payment History',
            style: GoogleFonts.syne(
                color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: AppColors.pink.withValues(alpha: 0.2), width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('TOTAL EARNED',
                    style: GoogleFonts.dmSans(
                        color: AppColors.pink.withValues(alpha: 0.7),
                        fontSize: 10,
                        letterSpacing: 1.2)),
                const SizedBox(height: 6),
                Text('GH₵ 3,480',
                    style: GoogleFonts.syne(
                        color: AppColors.textPrimary,
                        fontSize: 32,
                        fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _payments.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final p = _payments[i];
                final isPending = p.$4 == 'pending';
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface1,
                    borderRadius: BorderRadius.circular(14),
                    border:
                        Border.all(color: AppColors.border, width: 0.5),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Center(
                            child: Icon(Icons.payments_outlined,
                                color: AppColors.green, size: 16)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.$1,
                                style: GoogleFonts.dmSans(
                                    color: AppColors.textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600)),
                            Text(p.$3,
                                style: GoogleFonts.dmSans(
                                    color: AppColors.textSecondary,
                                    fontSize: 11)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(p.$2,
                              style: GoogleFonts.syne(
                                  color: AppColors.green,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700)),
                          Text(isPending ? 'Pending' : 'Paid',
                              style: GoogleFonts.dmSans(
                                  color: isPending
                                      ? AppColors.amber
                                      : AppColors.green,
                                  fontSize: 10)),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
//  CONNECT PAYMENT PAGE
// =============================================================
class _ConnectPaymentPage extends StatefulWidget {
  const _ConnectPaymentPage();

  @override
  State<_ConnectPaymentPage> createState() => _ConnectPaymentPageState();
}

class _ConnectPaymentPageState extends State<_ConnectPaymentPage> {
  int _tab = 0;
  bool _saved = false;
  final _bankName = TextEditingController();
  final _bankAccNum = TextEditingController();
  final _bankAccName = TextEditingController();
  final _momoNetwork = TextEditingController();
  final _momoNumber = TextEditingController();
  final _otherName = TextEditingController();
  final _otherDetails = TextEditingController();

  Future<void> _save() async {
    setState(() => _saved = true);
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: AppColors.green,
        content: Text('Payment method connected!',
            style: GoogleFonts.dmSans(color: Colors.white)),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        iconTheme: const IconThemeData(color: AppColors.pink),
        title: Text('Connect Payment',
            style: GoogleFonts.syne(
                color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: AppColors.pinkSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.pink.withValues(alpha: 0.3), width: 0.5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      color: AppColors.pink, size: 14),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'When a customer pays, you\'ll receive a notification and funds will be sent to your account.',
                      style: GoogleFonts.dmSans(
                          color: AppColors.pink, fontSize: 11, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['Bank Account', 'Mobile Money', 'Other']
                    .asMap()
                    .entries
                    .map((e) => GestureDetector(
                          onTap: () => setState(() => _tab = e.key),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 9),
                            decoration: BoxDecoration(
                              color: _tab == e.key
                                  ? AppColors.pinkSoft
                                  : AppColors.surface1,
                              borderRadius: BorderRadius.circular(50),
                              border: Border.all(
                                color: _tab == e.key
                                    ? AppColors.pink
                                    : AppColors.border,
                                width: _tab == e.key ? 1.5 : 0.5,
                              ),
                            ),
                            child: Text(e.value,
                                style: GoogleFonts.dmSans(
                                    color: _tab == e.key
                                        ? AppColors.pink
                                        : AppColors.textSecondary,
                                    fontSize: 12,
                                    fontWeight: _tab == e.key
                                        ? FontWeight.w600
                                        : FontWeight.w400)),
                          ),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 24),
            if (_tab == 0) ...[
              _DarkTextField(
                  controller: _bankName,
                  hint: 'Bank name (e.g. GCB, Absa, Fidelity)',
                  prefixIcon: Icons.account_balance_outlined),
              const SizedBox(height: 10),
              _DarkTextField(
                  controller: _bankAccNum,
                  hint: 'Account number',
                  prefixIcon: Icons.tag,
                  keyboardType: TextInputType.number),
              const SizedBox(height: 10),
              _DarkTextField(
                  controller: _bankAccName,
                  hint: 'Account holder name',
                  prefixIcon: Icons.person_outline),
            ] else if (_tab == 1) ...[
              _MoMoNetworkSelector(
                selected: _momoNetwork.text,
                onSelect: (v) => setState(() => _momoNetwork.text = v),
              ),
              const SizedBox(height: 12),
              _DarkTextField(
                  controller: _momoNumber,
                  hint: 'Mobile money number',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone),
            ] else ...[
              _DarkTextField(
                  controller: _otherName,
                  hint: 'Payment method name',
                  prefixIcon: Icons.credit_card_outlined),
              const SizedBox(height: 10),
              _DarkTextField(
                  controller: _otherDetails,
                  hint: 'Account details',
                  prefixIcon: Icons.info_outline,
                  maxLines: 2),
            ],
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.pink,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _saved ? null : _save,
                child: _saved
                    ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : Text('Connect Account',
                        style: GoogleFonts.syne(
                            fontWeight: FontWeight.w700, fontSize: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoMoNetworkSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;
  const _MoMoNetworkSelector(
      {required this.selected, required this.onSelect});

  static const _networks = [
    ('MTN MoMo', Color(0xFFFFCC00)),
    ('Vodafone', Colors.red),
    ('AirtelTigo', Colors.deepOrange),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Select Network',
            style: GoogleFonts.dmSans(
                color: AppColors.textSecondary, fontSize: 11)),
        const SizedBox(height: 8),
        Row(
          children: _networks
              .map((n) => Expanded(
                    child: GestureDetector(
                      onTap: () => onSelect(n.$1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: selected == n.$1
                              ? n.$2.withValues(alpha: 0.15)
                              : AppColors.surface1,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected == n.$1
                                ? n.$2
                                : AppColors.border,
                            width: selected == n.$1 ? 1.5 : 0.5,
                          ),
                        ),
                        child: Text(n.$1.split(' ')[0],
                            textAlign: TextAlign.center,
                            style: GoogleFonts.dmSans(
                                color: selected == n.$1
                                    ? n.$2
                                    : AppColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }
}

// =============================================================
//  SHARED FIELD WIDGETS
// =============================================================
class _DarkTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;

  const _DarkTextField({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.prefixIcon,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: GoogleFonts.dmSans(
            color: AppColors.textPrimary, fontSize: 13),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.dmSans(
              color: AppColors.textTertiary, fontSize: 13),
          prefixIcon: prefixIcon != null
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child:
                      Icon(prefixIcon!, color: AppColors.pink, size: 14),
                )
              : null,
          prefixIconConstraints:
              const BoxConstraints(minWidth: 44, minHeight: 44),
          filled: true,
          fillColor: AppColors.surface1,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.border, width: 0.5)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.border, width: 0.5)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                  color: AppColors.pink.withValues(alpha: 0.5), width: 1)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      );
}

class _ProfileField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final bool enabled;
  final TextInputType? keyboardType;
  final int maxLines;

  const _ProfileField({
    required this.label,
    required this.controller,
    required this.icon,
    required this.enabled,
    this.keyboardType,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: GoogleFonts.dmSans(
                  color: AppColors.textSecondary, fontSize: 11)),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            enabled: enabled,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: GoogleFonts.dmSans(
                color: AppColors.textPrimary, fontSize: 13),
            decoration: InputDecoration(
              prefixIcon: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Icon(icon, color: AppColors.pink, size: 14),
              ),
              prefixIconConstraints:
                  const BoxConstraints(minWidth: 44, minHeight: 44),
              filled: true,
              fillColor: enabled ? AppColors.surface2 : AppColors.surface1,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: AppColors.border, width: 0.5)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                      color: AppColors.pink.withValues(alpha: 0.3), width: 0.5)),
              disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: AppColors.border, width: 0.5)),
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 14),
            ),
          ),
        ],
      );
}