// =============================================================
//  CraftPro — Customer Dashboard
//  File: lib/screens/customer/customer_dashboard.dart
//
//  FEATURES:
//  - Social media-style post feed filtered by customer location
//  - Like, Save, Share, Book, Message on each post
//  - Craftsman portfolio viewer
//  - Payment flow with Paystack hook
//  - Post-service star rating
//  - Customer profile: avatar, name edit, logout, delete account
// =============================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/providers.dart';

// =============================================================
//  ROOT SHELL — 4 tabs
// =============================================================
class CustomerDashboard extends ConsumerStatefulWidget {
  const CustomerDashboard({super.key});

  @override
  ConsumerState<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends ConsumerState<CustomerDashboard> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _FeedTab(),
      const _OrdersTab(),
      const _MessagesTab(),
      const _ProfileTab(),
    ];

    return Scaffold(
      backgroundColor: AppColors.black,
      body: pages[_navIndex],
      bottomNavigationBar: _BottomNav(
        currentIndex: _navIndex,
        onTap: (i) => setState(() => _navIndex = i),
      ),
    );
  }
}

// =============================================================
//  FEED TAB  — social post stream
// =============================================================
class _FeedTab extends ConsumerWidget {
  const _FeedTab();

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
    final firstName = (user?.name.isNotEmpty == true) ? user!.name.split(' ').first : 'there';
    final location = user?.locationName ?? 'Accra';

    // ── Stub posts — replace with Firestore query:
    // FirebaseFirestore.instance
    //   .collection('posts')
    //   .where('serviceAreas', arrayContainsAny: user.serviceAreas)
    //   .orderBy('createdAt', descending: true)
    //   .snapshots()
    final posts = _stubPosts;

    return CustomScrollView(
      slivers: [
        // ── Top bar ──────────────────────────────────────────
        SliverToBoxAdapter(
          child: Container(
            color: AppColors.surface1,
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 14),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('CraftPro',
                        style: GoogleFonts.dancingScript(
                            color: AppColors.pink,
                            fontSize: 24,
                            fontWeight: FontWeight.w700)),
                    Row(
                      children: [
                        const FaIcon(FontAwesomeIcons.locationDot,
                            color: AppColors.pink, size: 9),
                        const SizedBox(width: 4),
                        Text(location,
                            style: GoogleFonts.dmSans(
                                color: AppColors.textSecondary,
                                fontSize: 11)),
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                // Search
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(
                          builder: (_) => const _SearchPage())),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.surface2,
                      borderRadius: BorderRadius.circular(10),
                      border:
                          Border.all(color: AppColors.border, width: 0.5),
                    ),
                    child: const Icon(Icons.search,
                        color: AppColors.textSecondary, size: 18),
                  ),
                ),
                const SizedBox(width: 8),
                // Saved posts
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(
                          builder: (_) => const _SavedPostsPage())),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.surface2,
                      borderRadius: BorderRadius.circular(10),
                      border:
                          Border.all(color: AppColors.border, width: 0.5),
                    ),
                    child: const FaIcon(FontAwesomeIcons.bookmark,
                        color: AppColors.textSecondary, size: 15),
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Greeting ─────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.syne(
                    fontSize: 19, fontWeight: FontWeight.w700),
                children: [
                  TextSpan(
                    text: '${_greeting()}, ',
                    style:
                        const TextStyle(color: AppColors.textSecondary),
                  ),
                  TextSpan(
                    text: firstName,
                    style: const TextStyle(color: AppColors.pink),
                  ),
                  const TextSpan(
                    text: ' 👋',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
          ),
        ),

        // ── Category chips ────────────────────────────────────
        SliverToBoxAdapter(
          child: _CategoryChips(),
        ),

        // ── Posts feed ────────────────────────────────────────
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, i) => _PostCard(post: posts[i]),
            childCount: posts.length,
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

// ── Stub post model (replace with Firestore model) ──────────
class _Post {
  final String id;
  final String craftsmanId;
  final String craftsmanName;
  final String craftsmanSpecialty;
  final String craftsmanLocation;
  final String? craftsmanAvatarUrl;
  final List<String> imageUrls; // empty = icon placeholder
  final String caption;
  final int likes;
  final bool isLiked;
  final bool isSaved;
  final String timeAgo;
  final double rating; // craftsman avg rating
  final bool homeService;

  _Post({
    required this.id,
    required this.craftsmanId,
    required this.craftsmanName,
    required this.craftsmanSpecialty,
    required this.craftsmanLocation,
    this.craftsmanAvatarUrl,
    required this.imageUrls,
    required this.caption,
    required this.likes,
    this.isLiked = false,
    this.isSaved = false,
    required this.timeAgo,
    required this.rating,
    this.homeService = false,
  });

  _Post copyWith({bool? isLiked, bool? isSaved, int? likes}) => _Post(
        id: id,
        craftsmanId: craftsmanId,
        craftsmanName: craftsmanName,
        craftsmanSpecialty: craftsmanSpecialty,
        craftsmanLocation: craftsmanLocation,
        craftsmanAvatarUrl: craftsmanAvatarUrl,
        imageUrls: imageUrls,
        caption: caption,
        likes: likes ?? this.likes,
        isLiked: isLiked ?? this.isLiked,
        isSaved: isSaved ?? this.isSaved,
        timeAgo: timeAgo,
        rating: rating,
        homeService: homeService,
      );
}

// Stub data — replace with Firestore stream
final List<_Post> _stubPosts = [
  _Post(
    id: 'p1',
    craftsmanId: 'c1',
    craftsmanName: 'James Osei',
    craftsmanSpecialty: 'Electrician',
    craftsmanLocation: 'East Legon, Accra',
    imageUrls: [],
    caption:
        'Just finished a full rewiring job in East Legon. Clean, safe, and up to standard. Need an electrician? Book me today! ⚡',
    likes: 24,
    timeAgo: '2h ago',
    rating: 4.9,
    homeService: true,
  ),
  _Post(
    id: 'p2',
    craftsmanId: 'c2',
    craftsmanName: 'Akua Mensah',
    craftsmanSpecialty: 'Painter',
    craftsmanLocation: 'Spintex, Accra',
    imageUrls: [],
    caption:
        'Interior transformation complete 🎨 Two rooms, premium emulsion, done in one day. Based in Spintex, serving all of Accra.',
    likes: 41,
    timeAgo: '5h ago',
    rating: 4.6,
    homeService: true,
  ),
  _Post(
    id: 'p3',
    craftsmanId: 'c3',
    craftsmanName: 'Kwame Asante',
    craftsmanSpecialty: 'Plumber',
    craftsmanLocation: 'Madina, Accra',
    imageUrls: [],
    caption:
        'Fixed a burst pipe and replaced a faulty water heater today. Always fast, always clean. 🔧 Madina & nearby areas.',
    likes: 18,
    timeAgo: '1d ago',
    rating: 4.8,
    homeService: false,
  ),
  _Post(
    id: 'p4',
    craftsmanId: 'c4',
    craftsmanName: 'Esi Boateng',
    craftsmanSpecialty: 'Carpenter',
    craftsmanLocation: 'Tema, Accra',
    imageUrls: [],
    caption:
        'Custom wardrobes built and fitted this week 🪵 Quality wood, smooth finish, measured to perfection. DM to order yours.',
    likes: 57,
    timeAgo: '2d ago',
    rating: 4.5,
    homeService: false,
  ),
];

// =============================================================
//  POST CARD
// =============================================================
class _PostCard extends StatefulWidget {
  final _Post post;
  const _PostCard({required this.post});

  @override
  State<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<_PostCard>
    with SingleTickerProviderStateMixin {
  late _Post _post;
  late AnimationController _heartAnim;
  late Animation<double> _heartScale;

  @override
  void initState() {
    super.initState();
    _post = widget.post;
    _heartAnim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 180));
    _heartScale = Tween(begin: 1.0, end: 1.4)
        .chain(CurveTween(curve: Curves.easeOut))
        .animate(_heartAnim);
  }

  @override
  void dispose() {
    _heartAnim.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() {
      _post = _post.copyWith(
        isLiked: !_post.isLiked,
        likes: _post.isLiked ? _post.likes - 1 : _post.likes + 1,
      );
    });
    _heartAnim.forward().then((_) => _heartAnim.reverse());
    // TODO: update Firestore: posts/{id}/likes
  }

  void _toggleSave() {
    setState(() => _post = _post.copyWith(isSaved: !_post.isSaved));
    // TODO: update Firestore: users/{uid}/savedPosts
  }

  void _share() {
    // TODO: use share_plus package:
    // Share.share('Check out ${_post.craftsmanName} on CraftPro!');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.surface2,
        content: Text('Share via share_plus package',
            style: GoogleFonts.dmSans(color: AppColors.textPrimary)),
      ),
    );
  }

  void _book() {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => _BookingPage(
                  craftsmanId: _post.craftsmanId,
                  craftsmanName: _post.craftsmanName,
                  specialty: _post.craftsmanSpecialty,
                )));
  }

  void _message() {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => _ChatPage(
                  customerName: _post.craftsmanName,
                  craftsmanId: _post.craftsmanId,
                )));
  }

  void _viewPortfolio() {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) =>
                _CraftsmanPortfolioPage(post: _post)));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(0, 0, 0, 1),
      color: AppColors.surface1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Post header ────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                // Avatar
                GestureDetector(
                  onTap: _viewPortfolio,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.pinkSoft,
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: AppColors.pink, width: 1.5),
                    ),
                    child: Center(
                      child: Text(
                        _post.craftsmanName[0],
                        style: GoogleFonts.syne(
                            color: AppColors.pink,
                            fontSize: 18,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: _viewPortfolio,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(_post.craftsmanName,
                                style: GoogleFonts.syne(
                                    color: AppColors.textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.pinkSoft,
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Text(_post.craftsmanSpecialty,
                                  style: GoogleFonts.dmSans(
                                      color: AppColors.pink,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const FaIcon(FontAwesomeIcons.locationDot,
                                color: AppColors.textTertiary, size: 9),
                            const SizedBox(width: 3),
                            Text(_post.craftsmanLocation,
                                style: GoogleFonts.dmSans(
                                    color: AppColors.textTertiary,
                                    fontSize: 10)),
                            const SizedBox(width: 8),
                            const FaIcon(FontAwesomeIcons.star,
                                color: AppColors.amber, size: 9),
                            const SizedBox(width: 2),
                            Text(_post.rating.toStringAsFixed(1),
                                style: GoogleFonts.dmSans(
                                    color: AppColors.amber,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600)),
                            if (_post.homeService) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.green.withValues(),
                                  borderRadius:
                                      BorderRadius.circular(50),
                                ),
                                child: Text('Home service',
                                    style: GoogleFonts.dmSans(
                                        color: AppColors.green,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Text(_post.timeAgo,
                    style: GoogleFonts.dmSans(
                        color: AppColors.textTertiary, fontSize: 10)),
              ],
            ),
          ),

          // ── Post image / placeholder ────────────────────────
          GestureDetector(
            onDoubleTap: _toggleLike,
            child: _post.imageUrls.isEmpty
                ? Container(
                    height: 220,
                    width: double.infinity,
                    color: AppColors.surface2,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(
                          _specialtyIcon(_post.craftsmanSpecialty),
                          color: AppColors.pink.withValues(),
                          size: 52,
                        ),
                        const SizedBox(height: 10),
                        Text('Work photos coming soon',
                            style: GoogleFonts.dmSans(
                                color: AppColors.textTertiary,
                                fontSize: 12)),
                      ],
                    ),
                  )
                : Image.network(
                    _post.imageUrls.first,
                    height: 260,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
          ),

          // ── Action row ─────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Row(
              children: [
                // Like
                ScaleTransition(
                  scale: _heartScale,
                  child: _ActionBtn(
                    icon: _post.isLiked
                        ? FontAwesomeIcons.solidHeart
                        : FontAwesomeIcons.heart,
                    label: '${_post.likes}',
                    color: _post.isLiked
                        ? Colors.redAccent
                        : AppColors.textSecondary,
                    onTap: _toggleLike,
                  ),
                ),
                const SizedBox(width: 4),
                // Message
                _ActionBtn(
                  icon: FontAwesomeIcons.commentDots,
                  label: 'Message',
                  color: AppColors.textSecondary,
                  onTap: _message,
                ),
                const SizedBox(width: 4),
                // Share
                _ActionBtn(
                  icon: FontAwesomeIcons.shareFromSquare,
                  label: 'Share',
                  color: AppColors.textSecondary,
                  onTap: _share,
                ),
                const Spacer(),
                // Save
                GestureDetector(
                  onTap: _toggleSave,
                  child: FaIcon(
                    _post.isSaved
                        ? FontAwesomeIcons.solidBookmark
                        : FontAwesomeIcons.bookmark,
                    size: 18,
                    color: _post.isSaved
                        ? AppColors.pink
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // ── Caption ────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Text(_post.caption,
                style: GoogleFonts.dmSans(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.5)),
          ),

          // ── Book + Portfolio buttons ───────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: _book,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                        color: AppColors.pink,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text('Book Now',
                            style: GoogleFonts.syne(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: _viewPortfolio,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                        color: AppColors.surface2,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: AppColors.border, width: 0.5),
                      ),
                      child: Center(
                        child: Text('Portfolio',
                            style: GoogleFonts.dmSans(
                                color: AppColors.textPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.w500)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Separator
          Container(
              height: 6, color: AppColors.black),
        ],
      ),
    );
  }

  FaIconData _specialtyIcon(String s) {
    switch (s.toLowerCase()) {
      case 'electrician':
        return FontAwesomeIcons.bolt;
      case 'painter':
        return FontAwesomeIcons.paintbrush;
      case 'plumber':
        return FontAwesomeIcons.wrench;
      case 'carpenter':
        return FontAwesomeIcons.hammer;
      case 'hairstylist':
        return FontAwesomeIcons.scissors;
      default:
        return FontAwesomeIcons.toolbox;
    }
  }
}

class _ActionBtn extends StatelessWidget {
  final FaIconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: [
              FaIcon(icon, color: color, size: 17),
              const SizedBox(width: 5),
              Text(label,
                  style: GoogleFonts.dmSans(
                      color: color, fontSize: 12, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      );
}

// =============================================================
//  CATEGORY CHIPS
// =============================================================
class _CategoryChips extends StatefulWidget {
  @override
  State<_CategoryChips> createState() => _CategoryChipsState();
}

class _CategoryChipsState extends State<_CategoryChips> {
  String _selected = 'All';

  static const _cats = [
    'All', 'Electrician', 'Painter', 'Plumber',
    'Carpenter', 'Hairstylist', 'Cleaner', 'Mechanic',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: _cats.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final cat = _cats[i];
          final sel = _selected == cat;
          return GestureDetector(
            onTap: () => setState(() => _selected = cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: sel ? AppColors.pink : AppColors.surface1,
                borderRadius: BorderRadius.circular(50),
                border: Border.all(
                  color: sel ? AppColors.pink : AppColors.border,
                  width: 0.5,
                ),
              ),
              child: Text(cat,
                  style: GoogleFonts.dmSans(
                      color: sel
                          ? Colors.white
                          : AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: sel
                          ? FontWeight.w600
                          : FontWeight.w400)),
            ),
          );
        },
      ),
    );
  }
}

// =============================================================
//  CRAFTSMAN PORTFOLIO PAGE
// =============================================================
class _CraftsmanPortfolioPage extends StatelessWidget {
  final _Post post;
  const _CraftsmanPortfolioPage({required this.post});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.surface1,
            iconTheme: const IconThemeData(color: AppColors.pink),
            title: Text(post.craftsmanName,
                style: GoogleFonts.syne(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700)),
            pinned: true,
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                // Profile header
                Container(
                  padding: const EdgeInsets.all(20),
                  color: AppColors.surface1,
                  child: Row(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: AppColors.pinkSoft,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.pink, width: 2),
                        ),
                        child: Center(
                          child: Text(post.craftsmanName[0],
                              style: GoogleFonts.syne(
                                  color: AppColors.pink,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(post.craftsmanName,
                                style: GoogleFonts.syne(
                                    color: AppColors.textPrimary,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 3),
                            Text(post.craftsmanSpecialty,
                                style: GoogleFonts.dmSans(
                                    color: AppColors.pink, fontSize: 12)),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                const FaIcon(FontAwesomeIcons.locationDot,
                                    color: AppColors.textTertiary, size: 10),
                                const SizedBox(width: 4),
                                Text(post.craftsmanLocation,
                                    style: GoogleFonts.dmSans(
                                        color: AppColors.textSecondary,
                                        fontSize: 11)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                ...List.generate(
                                  5,
                                  (i) => FaIcon(
                                    i < post.rating.floor()
                                        ? FontAwesomeIcons.solidStar
                                        : FontAwesomeIcons.star,
                                    color: AppColors.amber,
                                    size: 12,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(post.rating.toStringAsFixed(1),
                                    style: GoogleFonts.dmSans(
                                        color: AppColors.amber,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Stats row
                Container(
                  color: AppColors.surface1,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Row(
                    children: [
                      _StatPill(
                          icon: FontAwesomeIcons.house,
                          label: post.homeService
                              ? 'Home service ✓'
                              : 'Shop only'),
                      const SizedBox(width: 8),
                      _StatPill(
                          icon: FontAwesomeIcons.briefcase,
                          label: '48 jobs done'),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Action buttons
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.pink,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          icon: const FaIcon(FontAwesomeIcons.calendarCheck,
                              size: 13),
                          label: Text('Book Now',
                              style: GoogleFonts.syne(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13)),
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => _BookingPage(
                                        craftsmanId: post.craftsmanId,
                                        craftsmanName: post.craftsmanName,
                                        specialty: post.craftsmanSpecialty,
                                      ))),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.pink),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          icon: const FaIcon(FontAwesomeIcons.commentDots,
                              color: AppColors.pink, size: 13),
                          label: Text('Message',
                              style: GoogleFonts.dmSans(
                                  color: AppColors.pink,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13)),
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => _ChatPage(
                                        customerName: post.craftsmanName,
                                        craftsmanId: post.craftsmanId,
                                      ))),
                        ),
                      ),
                    ],
                  ),
                ),

                // Portfolio grid
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                  child: Row(
                    children: [
                      Text('Portfolio',
                          style: GoogleFonts.syne(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 8),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                  ),
                  itemCount: 6,
                  itemBuilder: (_, i) => Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface2,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: FaIcon(
                        _portfolioIcons[i % _portfolioIcons.length],
                        color: AppColors.pink.withValues(alpha: 0.3),
                        size: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _portfolioIcons = [
    FontAwesomeIcons.bolt,
    FontAwesomeIcons.wrench,
    FontAwesomeIcons.hammer,
    FontAwesomeIcons.paintbrush,
    FontAwesomeIcons.screwdriver,
    FontAwesomeIcons.toolbox,
  ];
}

class _StatPill extends StatelessWidget {
  final FaIconData icon;
  final String label;
  const _StatPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FaIcon(icon, color: AppColors.pink, size: 11),
            const SizedBox(width: 6),
            Text(label,
                style: GoogleFonts.dmSans(
                    color: AppColors.textSecondary, fontSize: 11)),
          ],
        ),
      );
}

// =============================================================
//  BOOKING PAGE
// =============================================================
class _BookingPage extends StatefulWidget {
  final String craftsmanId;
  final String craftsmanName;
  final String specialty;

  const _BookingPage({
    required this.craftsmanId,
    required this.craftsmanName,
    required this.specialty,
  });

  @override
  State<_BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<_BookingPage> {
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  final _noteCtrl = TextEditingController();
  bool _homeService = false;
  bool _loading = false;

  Future<void> _confirm() async {
    if (_selectedDate == null || _selectedTime == null) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1));
    // TODO: write booking to Firestore + send FCM to craftsman
    if (mounted) {
      setState(() => _loading = false);
      Navigator.pushReplacement(context,
          MaterialPageRoute(
              builder: (_) => _PaymentPage(
                    craftsmanName: widget.craftsmanName,
                    specialty: widget.specialty,
                    bookingDate:
                        '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                  )));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        iconTheme: const IconThemeData(color: AppColors.pink),
        title: Text('Book ${widget.craftsmanName}',
            style: GoogleFonts.syne(
                color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Craftsman summary
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface1,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border, width: 0.5),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46, height: 46,
                    decoration: BoxDecoration(
                        color: AppColors.pinkSoft,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.pink, width: 1.5)),
                    child: Center(
                      child: Text(widget.craftsmanName[0],
                          style: GoogleFonts.syne(
                              color: AppColors.pink,
                              fontSize: 18,
                              fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.craftsmanName,
                          style: GoogleFonts.syne(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700)),
                      Text(widget.specialty,
                          style: GoogleFonts.dmSans(
                              color: AppColors.pink, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            _Label('Select Date'),
            GestureDetector(
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(const Duration(days: 1)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 60)),
                  builder: (ctx, child) => Theme(
                    data: ThemeData.dark().copyWith(
                        colorScheme: const ColorScheme.dark(
                            primary: AppColors.pink)),
                    child: child!,
                  ),
                );
                if (d != null) setState(() => _selectedDate = d);
              },
              child: _DateTimeTile(
                icon: FontAwesomeIcons.calendarDay,
                label: _selectedDate == null
                    ? 'Choose a date'
                    : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                hasValue: _selectedDate != null,
              ),
            ),
            const SizedBox(height: 12),

            _Label('Select Time'),
            GestureDetector(
              onTap: () async {
                final t = await showTimePicker(
                  context: context,
                  initialTime: const TimeOfDay(hour: 9, minute: 0),
                  builder: (ctx, child) => Theme(
                    data: ThemeData.dark().copyWith(
                        colorScheme: const ColorScheme.dark(
                            primary: AppColors.pink)),
                    child: child!,
                  ),
                );
                if (t != null) setState(() => _selectedTime = t);
              },
              child: _DateTimeTile(
                icon: FontAwesomeIcons.clock,
                label: _selectedTime == null
                    ? 'Choose a time'
                    : _selectedTime!.format(context),
                hasValue: _selectedTime != null,
              ),
            ),
            const SizedBox(height: 12),

            // Home service toggle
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
                  const FaIcon(FontAwesomeIcons.house,
                      color: AppColors.pink, size: 14),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Text('Request home service',
                          style: GoogleFonts.dmSans(
                              color: AppColors.textPrimary, fontSize: 13))),
                  Switch(
                    value: _homeService,
                    onChanged: (v) => setState(() => _homeService = v),
                    activeThumbColor: AppColors.pink,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            _Label('Note (optional)'),
            TextField(
              controller: _noteCtrl,
              maxLines: 3,
              style: GoogleFonts.dmSans(
                  color: AppColors.textPrimary, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Describe the work needed...',
                hintStyle: GoogleFonts.dmSans(
                    color: AppColors.textTertiary, fontSize: 13),
                filled: true,
                fillColor: AppColors.surface1,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: AppColors.border, width: 0.5)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: AppColors.border, width: 0.5)),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedDate != null && _selectedTime != null
                      ? AppColors.pink
                      : AppColors.surface2,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed:
                    (_selectedDate == null || _selectedTime == null || _loading)
                        ? null
                        : _confirm,
                child: _loading
                    ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : Text('Confirm & Pay',
                        style: GoogleFonts.syne(
                            fontWeight: FontWeight.w700, fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: GoogleFonts.dmSans(
                color: AppColors.textSecondary, fontSize: 11)),
      );
}

class _DateTimeTile extends StatelessWidget {
  final FaIconData icon;
  final String label;
  final bool hasValue;
  const _DateTimeTile(
      {required this.icon, required this.label, required this.hasValue});

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: hasValue ? AppColors.pinkSoft : AppColors.surface1,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasValue ? AppColors.pink : AppColors.border,
            width: hasValue ? 1.5 : 0.5,
          ),
        ),
        child: Row(
          children: [
            FaIcon(icon,
                color: hasValue ? AppColors.pink : AppColors.textTertiary,
                size: 14),
            const SizedBox(width: 12),
            Text(label,
                style: GoogleFonts.dmSans(
                    color: hasValue
                        ? AppColors.pink
                        : AppColors.textTertiary,
                    fontSize: 13)),
            const Spacer(),
            const FaIcon(FontAwesomeIcons.chevronRight,
                color: AppColors.textTertiary, size: 11),
          ],
        ),
      );
}

// =============================================================
//  PAYMENT PAGE
// =============================================================
class _PaymentPage extends StatefulWidget {
  final String craftsmanName;
  final String specialty;
  final String bookingDate;

  const _PaymentPage({
    required this.craftsmanName,
    required this.specialty,
    required this.bookingDate,
  });

  @override
  State<_PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<_PaymentPage> {
  int _method = 0; // 0=MoMo 1=Card 2=Bank
  bool _paying = false;

  Future<void> _pay() async {
    setState(() => _paying = true);
    await Future.delayed(const Duration(seconds: 2));
    // TODO: call Paystack API:
    // PaystackPlugin.checkout(context, method: ..., charge: Charge()
    //   ..amount = 28000  // GH₵ 280 in pesewas
    //   ..email = user.email
    //   ..currency = 'GHS')
    // On success → write payment doc to Firestore
    // Cloud Function triggers FCM to craftsman
    if (mounted) {
      setState(() => _paying = false);
      Navigator.pushReplacement(context,
          MaterialPageRoute(
              builder: (_) => _PaymentSuccessPage(
                    craftsmanName: widget.craftsmanName,
                  )));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        iconTheme: const IconThemeData(color: AppColors.pink),
        title: Text('Payment',
            style: GoogleFonts.syne(
                color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface1,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border, width: 0.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Order Summary',
                      style: GoogleFonts.syne(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  _SummaryRow(label: 'Craftsman', value: widget.craftsmanName),
                  _SummaryRow(label: 'Service', value: widget.specialty),
                  _SummaryRow(label: 'Date', value: widget.bookingDate),
                  const Divider(color: AppColors.border, height: 20),
                  _SummaryRow(
                      label: 'Total',
                      value: 'GH₵ 280',
                      valueColor: AppColors.pink,
                      bold: true),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Text('Pay with',
                style: GoogleFonts.syne(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),

            // Payment method options
            ...[
              ('Mobile Money', FontAwesomeIcons.mobileScreenButton,
                  'MTN, Vodafone, AirtelTigo'),
              ('Card', FontAwesomeIcons.creditCard,
                  'Visa, Mastercard'),
              ('Bank Transfer', FontAwesomeIcons.buildingColumns,
                  'Any Ghanaian bank'),
            ].asMap().entries.map((e) {
              final sel = _method == e.key;
              final item = e.value;
              return GestureDetector(
                onTap: () => setState(() => _method = e.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: sel ? AppColors.pinkSoft : AppColors.surface1,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: sel ? AppColors.pink : AppColors.border,
                      width: sel ? 1.5 : 0.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      FaIcon(item.$2,
                          color: sel
                              ? AppColors.pink
                              : AppColors.textSecondary,
                          size: 16),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.$1,
                                style: GoogleFonts.dmSans(
                                    color: sel
                                        ? AppColors.pink
                                        : AppColors.textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600)),
                            Text(item.$3,
                                style: GoogleFonts.dmSans(
                                    color: AppColors.textTertiary,
                                    fontSize: 11)),
                          ],
                        ),
                      ),
                      if (sel)
                        const FaIcon(FontAwesomeIcons.circleCheck,
                            color: AppColors.pink, size: 16),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.pink,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _paying ? null : _pay,
                child: _paying
                    ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : Text('Pay GH₵ 280',
                        style: GoogleFonts.syne(
                            fontWeight: FontWeight.w700, fontSize: 15)),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text('Secured by Paystack',
                  style: GoogleFonts.dmSans(
                      color: AppColors.textTertiary, fontSize: 11)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  const _SummaryRow(
      {required this.label,
      required this.value,
      this.valueColor,
      this.bold = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Text(label,
                style: GoogleFonts.dmSans(
                    color: AppColors.textSecondary, fontSize: 12)),
            const Spacer(),
            Text(value,
                style: GoogleFonts.dmSans(
                    color: valueColor ?? AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight:
                        bold ? FontWeight.w700 : FontWeight.w500)),
          ],
        ),
      );
}

// =============================================================
//  PAYMENT SUCCESS + RATING PAGE
// =============================================================
class _PaymentSuccessPage extends StatefulWidget {
  final String craftsmanName;
  const _PaymentSuccessPage({required this.craftsmanName});

  @override
  State<_PaymentSuccessPage> createState() => _PaymentSuccessPageState();
}

class _PaymentSuccessPageState extends State<_PaymentSuccessPage> {
  int _rating = 0;
  final _reviewCtrl = TextEditingController();
  bool _submitted = false;

  Future<void> _submitRating() async {
    if (_rating == 0) return;
    // TODO: write rating to Firestore:
    // craftsmen/{id}/ratings collection
    // Update craftsman avg rating
    setState(() => _submitted = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 32),
              // Success icon
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  color: AppColors.green.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: FaIcon(FontAwesomeIcons.circleCheck,
                      color: AppColors.green, size: 40),
                ),
              ),
              const SizedBox(height: 20),
              Text('Payment Sent!',
                  style: GoogleFonts.syne(
                      color: AppColors.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(
                '${widget.craftsmanName} will receive a notification and confirm the booking.',
                textAlign: TextAlign.center,
                style: GoogleFonts.dmSans(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.5),
              ),
              const SizedBox(height: 40),

              if (!_submitted) ...[
                Text('Rate this service',
                    style: GoogleFonts.syne(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('How was your experience?',
                    style: GoogleFonts.dmSans(
                        color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    5,
                    (i) => GestureDetector(
                      onTap: () => setState(() => _rating = i + 1),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: FaIcon(
                          i < _rating
                              ? FontAwesomeIcons.solidStar
                              : FontAwesomeIcons.star,
                          color: AppColors.amber,
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _reviewCtrl,
                  maxLines: 3,
                  style: GoogleFonts.dmSans(
                      color: AppColors.textPrimary, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Leave a review (optional)...',
                    hintStyle: GoogleFonts.dmSans(
                        color: AppColors.textTertiary, fontSize: 13),
                    filled: true,
                    fillColor: AppColors.surface1,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: AppColors.border, width: 0.5)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: AppColors.border, width: 0.5)),
                    contentPadding: const EdgeInsets.all(14),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _rating > 0
                          ? AppColors.pink
                          : AppColors.surface2,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _rating == 0 ? null : _submitRating,
                    child: Text('Submit Rating',
                        style: GoogleFonts.syne(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: AppColors.green.withValues(alpha: 0.3), width: 0.5),
                  ),
                  child: Row(
                    children: [
                      const FaIcon(FontAwesomeIcons.circleCheck,
                          color: AppColors.green, size: 16),
                      const SizedBox(width: 10),
                      Text('Thanks for your rating!',
                          style: GoogleFonts.dmSans(
                              color: AppColors.green,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.pink),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    Navigator.popUntil(context, (r) => r.isFirst);
                  },
                  child: Text('Back to Feed',
                      style: GoogleFonts.syne(
                          color: AppColors.pink, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================
//  ORDERS TAB
// =============================================================
class _OrdersTab extends StatelessWidget {
  const _OrdersTab();

  static const _orders = [
    ('Electrical wiring', 'James Osei', 'Mar 28', 'completed', 'GH₵ 280'),
    ('Interior painting', 'Akua Mensah', 'Apr 2', 'pending', 'GH₵ 450'),
    ('Pipe repair', 'Kwame Asante', 'Apr 5', 'active', 'GH₵ 150'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        title: Text('My Orders',
            style: GoogleFonts.syne(
                color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _orders.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (_, i) {
          final o = _orders[i];
          final statusColor = o.$4 == 'completed'
              ? AppColors.green
              : o.$4 == 'active'
                  ? AppColors.pink
                  : AppColors.amber;

          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface1,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border, width: 0.5),
            ),
            child: Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                      child: FaIcon(FontAwesomeIcons.briefcase,
                          color: statusColor, size: 16)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(o.$1,
                          style: GoogleFonts.dmSans(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                      Text('${o.$2} · ${o.$3}',
                          style: GoogleFonts.dmSans(
                              color: AppColors.textSecondary, fontSize: 11)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(o.$5,
                        style: GoogleFonts.syne(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Text(
                          o.$4[0].toUpperCase() + o.$4.substring(1),
                          style: GoogleFonts.dmSans(
                              color: statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// =============================================================
//  MESSAGES TAB
// =============================================================
class _MessagesTab extends StatelessWidget {
  const _MessagesTab();

  static const _convos = [
    ('James Osei', 'Perfect. See you at 9.', '2:18 PM', 1),
    ('Akua Mensah', 'I will bring the supplies.', 'Yesterday', 0),
    ('Kwame Asante', 'On my way!', 'Mon', 2),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        title: Text('Messages',
            style: GoogleFonts.syne(
                color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _convos.length,
        separatorBuilder: (_, _) =>
            Divider(color: AppColors.border, height: 0.5, thickness: 0.5),
        itemBuilder: (_, i) {
          final c = _convos[i];
          return ListTile(
            tileColor: AppColors.surface1,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.pinkSoft,
              child: Text(c.$1[0],
                  style: GoogleFonts.syne(
                      color: AppColors.pink,
                      fontWeight: FontWeight.w700,
                      fontSize: 16)),
            ),
            title: Text(c.$1,
                style: GoogleFonts.dmSans(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
            subtitle: Text(c.$2,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.dmSans(
                    color: AppColors.textSecondary, fontSize: 11)),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(c.$3,
                    style: GoogleFonts.dmSans(
                        color: AppColors.textTertiary, fontSize: 10)),
                if (c.$4 > 0) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                        color: AppColors.pink,
                        borderRadius: BorderRadius.circular(50)),
                    child: Text('${c.$4}',
                        style: GoogleFonts.dmSans(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ],
            ),
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => _ChatPage(
                          customerName: c.$1,
                          craftsmanId: 'c${i + 1}',
                        ))),
          );
        },
      ),
    );
  }
}

// Chat page
class _ChatPage extends StatefulWidget {
  final String customerName;
  final String craftsmanId;
  const _ChatPage({required this.customerName, required this.craftsmanId});

  @override
  State<_ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<_ChatPage> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();

  final List<(String, bool, String)> _messages = [
    ('Hi, are you available this week?', true, '10:00 AM'),
    ('Yes, I am free from Wednesday.', false, '10:05 AM'),
    ('Perfect. See you at 9.', true, '10:22 AM'),
  ];

  void _send() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add((text, true, _timeNow()));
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
              backgroundColor: AppColors.pinkSoft,
              child: Text(widget.customerName[0],
                  style: GoogleFonts.syne(
                      color: AppColors.pink, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 10),
            Text(widget.customerName,
                style: GoogleFonts.syne(
                    color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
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
                  alignment: m.$2
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.72),
                    decoration: BoxDecoration(
                      color: m.$2 ? AppColors.pink : AppColors.surface2,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: m.$2
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        Text(m.$1,
                            style: GoogleFonts.dmSans(
                                color: m.$2
                                    ? Colors.white
                                    : AppColors.textPrimary,
                                fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(m.$3,
                            style: GoogleFonts.dmSans(
                                color: m.$2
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

// =============================================================
//  PROFILE TAB
// =============================================================
class _ProfileTab extends ConsumerStatefulWidget {
  const _ProfileTab();

  @override
  ConsumerState<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends ConsumerState<_ProfileTab> {
  bool _editing = false;
  final _nameCtrl = TextEditingController(text: 'Abena Frempong');
  final _emailCtrl = TextEditingController(text: 'abena@example.com');
  final _phoneCtrl = TextEditingController(text: '+233 20 000 0000');

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.asData?.value;

    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        title: Text('My Profile',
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
            // Avatar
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
                    onTap: () {
                      // Hook image_picker here
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                          color: AppColors.pink, shape: BoxShape.circle),
                      child: const FaIcon(FontAwesomeIcons.camera,
                          color: Colors.white, size: 12),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(user?.locationName ?? 'Accra',
                style: GoogleFonts.dmSans(
                    color: AppColors.textTertiary, fontSize: 11)),
            const SizedBox(height: 24),

            _Field('Full Name', _nameCtrl, enabled: _editing),
            const SizedBox(height: 12),
            _Field('Email', _emailCtrl,
                enabled: _editing,
                keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 12),
            _Field('Phone', _phoneCtrl,
                enabled: _editing, keyboardType: TextInputType.phone),
            const SizedBox(height: 24),

            // Settings rows
            _Row(icon: FontAwesomeIcons.locationDot, label: 'Change Location',
                onTap: () => context.push('/location')),
            _Row(icon: FontAwesomeIcons.clockRotateLeft, label: 'Order History',
                onTap: () {}),
            _Row(icon: FontAwesomeIcons.bell, label: 'Notifications',
                onTap: () {}),
            _Row(icon: FontAwesomeIcons.shield, label: 'Privacy & Security',
                onTap: () {}),
            _Row(icon: FontAwesomeIcons.circleQuestion, label: 'Help & Support',
                onTap: () {}),
            const SizedBox(height: 20),

            // Sign out
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const FaIcon(FontAwesomeIcons.rightFromBracket,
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
                  // authService.signOut() then context.go('/role')
                },
              ),
            ),
            const SizedBox(height: 10),

            // Delete account
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    backgroundColor: AppColors.surface1,
                    title: Text('Delete account?',
                        style: GoogleFonts.syne(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700)),
                    content: Text(
                        'This will permanently delete your account and all your data.',
                        style: GoogleFonts.dmSans(
                            color: AppColors.textSecondary, fontSize: 13)),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text('Cancel',
                              style: GoogleFonts.dmSans(
                                  color: AppColors.pink))),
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
                        color: AppColors.textTertiary, fontSize: 12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final bool enabled;
  final TextInputType? keyboardType;
  const _Field(this.label, this.ctrl,
      {required this.enabled, this.keyboardType});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: GoogleFonts.dmSans(
                  color: AppColors.textSecondary, fontSize: 11)),
          const SizedBox(height: 6),
          TextField(
            controller: ctrl,
            enabled: enabled,
            keyboardType: keyboardType,
            style: GoogleFonts.dmSans(
                color: AppColors.textPrimary, fontSize: 13),
            decoration: InputDecoration(
              filled: true,
              fillColor:
                  enabled ? AppColors.surface2 : AppColors.surface1,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.border, width: 0.5)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                      color: AppColors.pink.withValues(alpha: 0.3), width: 0.5)),
              disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: AppColors.border, width: 0.5)),
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 13),
            ),
          ),
        ],
      );
}

class _Row extends StatelessWidget {
  final FaIconData icon;
  final String label;
  final VoidCallback onTap;
  const _Row({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface1,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border, width: 0.5),
          ),
          child: Row(
            children: [
              FaIcon(icon, color: AppColors.pink, size: 14),
              const SizedBox(width: 14),
              Expanded(
                  child: Text(label,
                      style: GoogleFonts.dmSans(
                          color: AppColors.textPrimary, fontSize: 13))),
              const FaIcon(FontAwesomeIcons.chevronRight,
                  color: AppColors.textTertiary, size: 11),
            ],
          ),
        ),
      );
}

// =============================================================
//  SEARCH PAGE
// =============================================================
class _SearchPage extends StatefulWidget {
  const _SearchPage();

  @override
  State<_SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<_SearchPage> {
  final _ctrl = TextEditingController();
  String _query = '';

  List<_Post> get _results => _stubPosts
      .where((p) =>
          p.craftsmanName.toLowerCase().contains(_query.toLowerCase()) ||
          p.craftsmanSpecialty.toLowerCase().contains(_query.toLowerCase()) ||
          p.craftsmanLocation.toLowerCase().contains(_query.toLowerCase()))
      .toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        iconTheme: const IconThemeData(color: AppColors.pink),
        title: TextField(
          controller: _ctrl,
          autofocus: true,
          onChanged: (v) => setState(() => _query = v),
          style:
              GoogleFonts.dmSans(color: AppColors.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Search craftsmen, services...',
            hintStyle:
                GoogleFonts.dmSans(color: AppColors.textTertiary, fontSize: 14),
            border: InputBorder.none,
          ),
        ),
      ),
      body: _query.isEmpty
          ? Center(
              child: Text('Start typing to search',
                  style: GoogleFonts.dmSans(color: AppColors.textTertiary)))
          : _results.isEmpty
              ? Center(
                  child: Text('No results for "$_query"',
                      style: GoogleFonts.dmSans(
                          color: AppColors.textTertiary)))
              : ListView.builder(
                  itemCount: _results.length,
                  itemBuilder: (_, i) => _PostCard(post: _results[i]),
                ),
    );
  }
}

// =============================================================
//  SAVED POSTS PAGE
// =============================================================
class _SavedPostsPage extends StatelessWidget {
  const _SavedPostsPage();

  @override
  Widget build(BuildContext context) {
    final saved = _stubPosts.where((p) => p.isSaved).toList();

    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        iconTheme: const IconThemeData(color: AppColors.pink),
        title: Text('Saved Posts',
            style: GoogleFonts.syne(
                color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: saved.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const FaIcon(FontAwesomeIcons.bookmark,
                      color: AppColors.textTertiary, size: 36),
                  const SizedBox(height: 12),
                  Text('No saved posts yet',
                      style: GoogleFonts.dmSans(
                          color: AppColors.textTertiary, fontSize: 13)),
                ],
              ),
            )
          : ListView.builder(
              itemCount: saved.length,
              itemBuilder: (_, i) => _PostCard(post: saved[i]),
            ),
    );
  }
}

// =============================================================
//  BOTTOM NAV
// =============================================================
class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _BottomNav({required this.currentIndex, required this.onTap});

  static const _items = [
    (FontAwesomeIcons.house, 'Feed'),
    (FontAwesomeIcons.box, 'Orders'),
    (FontAwesomeIcons.commentDots, 'Messages'),
    (FontAwesomeIcons.circleUser, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface1,
          border: Border(
              top: BorderSide(color: AppColors.border, width: 0.5)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: List.generate(
              _items.length,
              (i) => Expanded(
                    child: GestureDetector(
                      onTap: () => onTap(i),
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FaIcon(_items[i].$1,
                              size: 19,
                              color: currentIndex == i
                                  ? AppColors.pink
                                  : AppColors.textTertiary),
                          const SizedBox(height: 4),
                          Text(_items[i].$2,
                              style: GoogleFonts.dmSans(
                                  fontSize: 9,
                                  color: currentIndex == i
                                      ? AppColors.pink
                                      : AppColors.textTertiary)),
                        ],
                      ),
                    ),
                  )),
        ),
      );
}

// =============================================================
//  FIRESTORE CONNECTION GUIDE
// =============================================================
//
//  Posts collection structure:
//  /posts/{postId}
//    craftsmanId: string
//    craftsmanName: string
//    craftsmanSpecialty: string
//    craftsmanLocation: string
//    serviceAreas: List<String>   ← used for location filtering
//    imageUrls: List<String>
//    caption: string
//    likes: number
//    createdAt: Timestamp
//
//  Feed query (filter by customer location):
//  FirebaseFirestore.instance
//    .collection('posts')
//    .where('serviceAreas', arrayContainsAny: user.serviceAreas)
//    .orderBy('createdAt', descending: true)
//    .snapshots()
//
//  Likes:
//  /posts/{postId}/likedBy/{userId}  → set/delete document
//
//  Saved posts:
//  /users/{userId}/savedPosts/{postId}  → set/delete document
//
//  Payment flow:
//  1. Customer pays via Paystack
//  2. On success: write /payments/{id} to Firestore
//  3. Cloud Function triggers FCM notification to craftsman
//  4. Craftsman taps "Confirm receipt" → updates payment doc
//
//  Rating:
//  /craftsmen/{craftsmanId}/ratings/{ratingId}
//    customerId, stars, review, createdAt
//  Cloud Function recalculates avg on write
//
// =============================================================