import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/app_theme.dart';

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

  factory CraftPost.fromMap(Map<String, dynamic> d) {
    final urls = d['image_urls'] is List
        ? List<String>.from(d['image_urls'] as List)
        : <String>[];
    final rawVideos = d['is_video'];
    final List<bool> videos = rawVideos is List
        ? List<bool>.from(rawVideos)
        : List.generate(urls.length, (_) => false);
    final rawLikes = d['likes'];
    final int likesCount = rawLikes is List
        ? rawLikes.length
        : (rawLikes is int ? rawLikes : 0);
    return CraftPost(
      id: d['id']?.toString() ?? '',
      craftsmanId: d['craftsman_id'] as String? ?? '',
      craftsmanName: d['craftsman_name'] as String? ?? '',
      craftsmanSpecialty: d['craft_type'] as String? ?? '',
      craftsmanLocation: d['location'] as String? ?? '',
      imageUrls: urls,
      isVideo: videos,
      caption: d['caption'] as String? ?? '',
      likes: likesCount,
      createdAt: d['created_at'] is String
          ? DateTime.tryParse(d['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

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

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final files = await picker.pickMultiImage(imageQuality: 85);
    if (files.isNotEmpty) {
      setState(() {
        for (final f in files) {
          if (_media.length < 10) _media.add(_MediaItem(file: f, isVideo: false));
        }
      });
    }
  }

  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (file != null && _media.length < 10) {
      setState(() => _media.add(_MediaItem(file: file, isVideo: false)));
    }
  }

  Future<void> _pickVideo() async {
    final picker = ImagePicker();
    final file = await picker.pickVideo(
        source: ImageSource.gallery, maxDuration: const Duration(minutes: 3));
    if (file != null && _media.length < 10) {
      setState(() => _media.add(_MediaItem(file: file, isVideo: true)));
    }
  }

  Future<void> _recordVideo() async {
    final picker = ImagePicker();
    final file = await picker.pickVideo(
        source: ImageSource.camera, maxDuration: const Duration(minutes: 3));
    if (file != null && _media.length < 10) {
      setState(() => _media.add(_MediaItem(file: file, isVideo: true)));
    }
  }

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
                icon: isVideo ? Icons.videocam_outlined : Icons.photo_library_outlined,
                label: 'Choose from Gallery',
                onTap: () {
                  Navigator.pop(context);
                  isVideo ? _pickVideo() : _pickImages();
                },
              ),
              const SizedBox(height: 10),
              _SourceTile(
                icon: isVideo ? Icons.play_circle_outline : Icons.camera_alt_outlined,
                label: isVideo ? 'Record Video' : 'Take Photo',
                onTap: () {
                  Navigator.pop(context);
                  isVideo ? _recordVideo() : _takePhoto();
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _post() async {
    if (_captionCtrl.text.trim().isEmpty && _media.isEmpty) {
      _snack('Add a caption or media before posting.', isError: true);
      return;
    }
    setState(() => _posting = true);

    try {
      final uid = supabase.auth.currentUser?.id;
      if (uid == null) throw Exception('Not signed in');

      final List<String> uploadedUrls = [];
      final List<bool> videoFlags = [];

      for (final item in _media) {
        final ext = item.isVideo ? 'mp4' : 'jpg';
        final path =
            'posts/$uid/${DateTime.now().millisecondsSinceEpoch}_${uploadedUrls.length}.$ext';
        final bytes = await File(item.file.path).readAsBytes();
        await supabase.storage.from('posts').uploadBinary(path, bytes);
        uploadedUrls.add(supabase.storage.from('posts').getPublicUrl(path));
        videoFlags.add(item.isVideo);
      }

      final userRow = await supabase
          .from('users')
          .select()
          .eq('id', uid)
          .maybeSingle();
      final data = userRow ?? {};

      await supabase.from('posts').insert({
        'craftsman_id': uid,
        'craftsman_name': data['name'] ?? '',
        'craft_type': data['craft_type'] ?? '',
        'location': data['location_name'] ?? '',
        'service_areas': data['service_areas'] ?? [],
        'image_urls': uploadedUrls,
        'is_video': videoFlags,
        'caption': _captionCtrl.text.trim(),
        'likes': <String>[],
        'saves': <String>[],
        'created_at': DateTime.now().toIso8601String(),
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
      content: Text(msg, style: GoogleFonts.dmSans(color: Colors.white)),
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
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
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
            TextField(
              controller: _captionCtrl,
              maxLines: 4,
              style: GoogleFonts.dmSans(color: AppColors.textPrimary, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Describe your work — materials used, service type, outcome...',
                hintStyle: GoogleFonts.dmSans(color: AppColors.textTertiary, fontSize: 13),
                filled: true,
                fillColor: AppColors.surface1,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border, width: 0.5)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border, width: 0.5)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: AppColors.pink.withValues(alpha: 0.5), width: 1)),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
            const SizedBox(height: 20),

            Row(children: [
              Expanded(
                child: _PickerButton(
                  icon: Icons.image_outlined,
                  label: 'Add Photos',
                  isPrimary: true,
                  onTap: () => _showMediaPicker(isVideo: false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _PickerButton(
                  icon: Icons.videocam_outlined,
                  label: 'Add Video',
                  onTap: () => _showMediaPicker(isVideo: true),
                ),
              ),
            ]),
            const SizedBox(height: 16),

            if (_media.isNotEmpty) ...[
              Row(children: [
                Text('${_media.length}/10 files',
                    style: GoogleFonts.dmSans(color: AppColors.textTertiary, fontSize: 11)),
                const Spacer(),
                GestureDetector(
                  onTap: () => setState(() => _media.clear()),
                  child: Text('Clear all',
                      style: GoogleFonts.dmSans(color: Colors.redAccent, fontSize: 11)),
                ),
              ]),
              const SizedBox(height: 10),
            ],

            if (_media.isNotEmpty)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8),
                itemCount: _media.length,
                itemBuilder: (_, i) => _MediaThumb(
                  item: _media[i],
                  onRemove: () => setState(() => _media.removeAt(i)),
                ),
              )
            else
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
                            borderRadius: BorderRadius.circular(14)),
                        child: const Center(
                          child: Icon(Icons.photo_library_outlined,
                              color: AppColors.pink, size: 26),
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
              child: Row(children: [
                const Icon(Icons.location_on_outlined, color: AppColors.pink, size: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Visible to customers in your service area',
                      style: GoogleFonts.dmSans(
                          color: AppColors.textTertiary, fontSize: 11, height: 1.4)),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isPrimary;
  final VoidCallback onTap;
  const _PickerButton(
      {required this.icon, required this.label, this.isPrimary = false, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: isPrimary ? AppColors.pinkSoft : AppColors.surface1,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: isPrimary ? AppColors.pink.withValues(alpha: 0.5) : AppColors.border,
                width: isPrimary ? 1 : 0.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.pink, size: 16),
              const SizedBox(width: 8),
              Text(label,
                  style: GoogleFonts.dmSans(
                      color: isPrimary ? AppColors.pink : AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
}

class _SourceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SourceTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface2,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border, width: 0.5),
          ),
          child: Row(children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                  color: AppColors.pinkSoft,
                  borderRadius: BorderRadius.circular(10)),
              child: Center(child: Icon(icon, color: AppColors.pink, size: 18)),
            ),
            const SizedBox(width: 14),
            Text(label,
                style: GoogleFonts.dmSans(
                    color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
            const Spacer(),
            const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 16),
          ]),
        ),
      );
}

class _MediaThumb extends StatelessWidget {
  final _MediaItem item;
  final VoidCallback onRemove;
  const _MediaThumb({required this.item, required this.onRemove});

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: item.isVideo
                ? Container(
                    color: AppColors.surface2,
                    child: const Center(
                        child: Icon(Icons.play_circle_outline,
                            color: AppColors.pink, size: 32)))
                : Image.file(File(item.file.path), fit: BoxFit.cover),
          ),
          if (item.isVideo)
            Positioned(
              bottom: 6, left: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                    color: Colors.black54, borderRadius: BorderRadius.circular(4)),
                child: const Text('VIDEO',
                    style: TextStyle(color: Colors.white, fontSize: 8)),
              ),
            ),
          Positioned(
            top: 4, right: 4,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 22, height: 22,
                decoration: const BoxDecoration(
                    color: Colors.redAccent, shape: BoxShape.circle),
                child: const Icon(Icons.close, color: Colors.white, size: 13),
              ),
            ),
          ),
        ],
      );
}

class CustomerPostFeedPage extends StatefulWidget {
  const CustomerPostFeedPage({super.key});

  @override
  State<CustomerPostFeedPage> createState() => _CustomerPostFeedPageState();
}

class _CustomerPostFeedPageState extends State<CustomerPostFeedPage> {
  List<CraftPost> _posts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await supabase
        .from('posts')
        .select()
        .order('created_at', ascending: false)
        .limit(50);
    if (mounted) {
      setState(() {
        _posts = rows.map((r) => CraftPost.fromMap(r)).toList();
        _loading = false;
      });
    }
  }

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
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.pink))
          : _posts.isEmpty
              ? Center(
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
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: _posts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _PostCard(post: _posts[i]),
                ),
    );
  }
}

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
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(children: [
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.pink, width: 1.5),
                ),
                child: Center(
                  child: Text(
                      post.craftsmanName.isNotEmpty ? post.craftsmanName[0] : '?',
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
                    Row(children: [
                      if (post.craftsmanSpecialty.isNotEmpty) ...[
                        Text(post.craftsmanSpecialty,
                            style: GoogleFonts.dmSans(
                                color: AppColors.pink, fontSize: 10)),
                        Text(' · ',
                            style: GoogleFonts.dmSans(
                                color: AppColors.textTertiary, fontSize: 10)),
                      ],
                      const Icon(Icons.location_on_outlined,
                          color: AppColors.textTertiary, size: 10),
                      const SizedBox(width: 3),
                      Text(post.craftsmanLocation,
                          style: GoogleFonts.dmSans(
                              color: AppColors.textTertiary, fontSize: 10)),
                    ]),
                  ],
                ),
              ),
              Text(_timeAgo(post.createdAt),
                  style: GoogleFonts.dmSans(
                      color: AppColors.textTertiary, fontSize: 10)),
            ]),
          ),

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
                        placeholder: (_, _) =>
                            Container(color: AppColors.surface2),
                        errorWidget: (_, _, _) => Container(
                            color: AppColors.surface2,
                            child: const Center(
                                child: Icon(Icons.warning_amber_outlined,
                                    color: AppColors.textTertiary))),
                      ),
                      if (isVid)
                        const Center(
                          child: Icon(Icons.play_circle_outline,
                              color: Colors.white, size: 48),
                        ),
                    ],
                  );
                },
              ),
            ),
            if (post.imageUrls.length > 1)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(post.imageUrls.length, (i) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: _currentImage == i ? 16 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _currentImage == i ? AppColors.pink : AppColors.border,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    );
                  }),
                ),
              ),
          ],

          if (post.caption.isNotEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(14, hasMedia ? 4 : 0, 14, 0),
              child: Text(post.caption,
                  style: GoogleFonts.dmSans(
                      color: AppColors.textPrimary, fontSize: 13, height: 1.5)),
            ),

          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 14, 12),
            child: Row(children: [
              GestureDetector(
                onTap: _toggleLike,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: _liked
                        ? AppColors.pink.withValues(alpha: 0.12)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Row(children: [
                    Icon(
                      _liked ? Icons.favorite : Icons.favorite_border,
                      color: _liked ? AppColors.pink : AppColors.textSecondary,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text('$_likes',
                        style: GoogleFonts.dmSans(
                            color: _liked ? AppColors.pink : AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  child: Row(children: [
                    const Icon(Icons.chat_bubble_outline,
                        color: AppColors.textSecondary, size: 16),
                    const SizedBox(width: 6),
                    Text('Message',
                        style: GoogleFonts.dmSans(
                            color: AppColors.textSecondary, fontSize: 12)),
                  ]),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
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
            ]),
          ),
        ],
      ),
    );
  }
}