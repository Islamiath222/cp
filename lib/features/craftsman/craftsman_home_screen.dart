import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/services/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../models/post_model.dart';

class CraftsmanHomeScreen extends ConsumerWidget {
  const CraftsmanHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final userAsync = ref.watch(currentUserProvider);
    final postsAsync = ref.watch(craftsmanPostsProvider(uid));
    final user = userAsync.asData?.value;

    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              color: AppColors.surface1,
              child: Row(children: [
                Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('My Dashboard',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary)),
                      if (user?.locationName != null)
                        Row(children: [
                          const Icon(Icons.location_on,
                              size: 12, color: AppColors.pink),
                          const SizedBox(width: 4),
                          Text(
                            user!.locationName ?? 'Location not set',
                            style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary),
                          ),
                        ]),
                    ]),
                const Spacer(),
                GestureDetector(
                  onTap: () => context.push('/craftsman/profile'),
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.pinkSoft,
                    backgroundImage:
                        (user?.photoUrl?.isNotEmpty == true)
                            ? CachedNetworkImageProvider(user!.photoUrl!)
                            : null,
                    child: user?.photoUrl == null ||
                            user!.photoUrl!.isEmpty
                        ? Text(
                            (user?.name ?? 'C')[0].toUpperCase(),
                            style: const TextStyle(
                                color: AppColors.pink,
                                fontWeight: FontWeight.bold),
                          )
                        : null,
                  ),
                ),
              ]),
            ),

            // Create post banner
            GestureDetector(
              onTap: () => context.push('/craftsman/create-post'),
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.pink,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                        color: AppColors.pink.withValues(alpha:0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6))
                  ],
                ),
                child: Row(children: [
                  const Icon(Icons.add_photo_alternate_rounded,
                      color: Colors.white, size: 24),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Share your work',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14)),
                          Text('Add photos, videos or links',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 11)),
                        ]),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      color: Colors.white, size: 14),
                ]),
              ),
            ),

            // Section title
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('My Posts',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  postsAsync.when(
                    data: (posts) => Text('${posts.length} posts',
                        style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12)),
                    loading: () => const SizedBox(),
                    error: (_, _) => const SizedBox(),
                  ),
                ],
              ),
            ),

            // Posts
            Expanded(
              child: postsAsync.when(
                loading: () => const Center(
                    child:
                        CircularProgressIndicator(color: AppColors.pink)),
                error: (e, _) => Center(
                    child: Text('Error: $e',
                        style: const TextStyle(
                            color: AppColors.textSecondary))),
                data: (posts) {
                  if (posts.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.photo_camera_outlined,
                              size: 64, color: AppColors.textTertiary),
                          const SizedBox(height: 16),
                          const Text('No posts yet',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary)),
                          const SizedBox(height: 8),
                          const Text('Share your first piece of work!',
                              style: TextStyle(
                                  color: AppColors.textSecondary)),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () =>
                                context.push('/craftsman/create-post'),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.pink),
                            icon: const Icon(Icons.add),
                            label: const Text('Create Post'),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: posts.length,
                    separatorBuilder: (_, _) =>
                        Container(height: 8, color: AppColors.black),
                    itemBuilder: (_, i) => _PostCard(post: posts[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostCard extends ConsumerStatefulWidget {
  final PostModel post;
  const _PostCard({required this.post});

  @override
  ConsumerState<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends ConsumerState<_PostCard> {
  int _imgIndex = 0;

  String get uid => FirebaseAuth.instance.currentUser?.uid ?? '';
  bool get isLiked => widget.post.likes.contains(uid);

  String _timeAgo(DateTime dt) {
    final d = DateTime.now().difference(dt);
    if (d.inMinutes < 1) return 'Just now';
    if (d.inMinutes < 60) return '${d.inMinutes}m ago';
    if (d.inHours < 24) return '${d.inHours}h ago';
    return '${d.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.post;
    return Container(
      color: AppColors.surface1,
      child:
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: Row(children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.pinkSoft,
              backgroundImage: p.craftsmanImage.isNotEmpty
                  ? CachedNetworkImageProvider(p.craftsmanImage)
                  : null,
              child: p.craftsmanImage.isEmpty
                  ? Text(p.craftsmanName[0].toUpperCase(),
                      style: const TextStyle(
                          color: AppColors.pink,
                          fontWeight: FontWeight.bold))
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.craftsmanName,
                        style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13)),
                    Text(
                      '${p.craftType} · ${_timeAgo(p.createdAt.toDate())}',
                      style: const TextStyle(
                          color: AppColors.textTertiary, fontSize: 11),
                    ),
                  ]),
            ),
          ]),
        ),

        // Title
        if (p.title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
            child: Text(p.title,
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14)),
          ),

        // Description
        if (p.caption.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
            child: Text(p.caption,
                style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.4),
                maxLines: 4,
                overflow: TextOverflow.ellipsis),
          ),

        // Images
        if (p.imageUrls.isNotEmpty) ...[
          SizedBox(
            height: 240,
            child: PageView.builder(
              itemCount: p.imageUrls.length,
              onPageChanged: (i) => setState(() => _imgIndex = i),
              itemBuilder: (_, i) => CachedNetworkImage(
                imageUrl: p.imageUrls[i],
                fit: BoxFit.cover,
                placeholder: (_, _) =>
                    Container(color: AppColors.surface2),
                errorWidget: (_, _, _) => Container(
                  color: AppColors.surface2,
                  child: const Center(
                      child: Icon(Icons.broken_image,
                          color: AppColors.textTertiary)),
                ),
              ),
            ),
          ),
          if (p.imageUrls.length > 1)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                    p.imageUrls.length,
                    (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin:
                              const EdgeInsets.symmetric(horizontal: 3),
                          width: _imgIndex == i ? 16 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _imgIndex == i
                                ? AppColors.pink
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        )),
              ),
            ),
        ],

        // Video links
        if (p.videoUrls.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
            child: Column(
              children: p.videoUrls
                  .map((v) => Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.surface2,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: AppColors.border, width: 0.5),
                        ),
                        child: Row(children: [
                          const Icon(Icons.play_circle_outline,
                              color: AppColors.pink, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(v,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12)),
                          ),
                        ]),
                      ))
                  .toList(),
            ),
          ),

        // Like + location
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
          child: Row(children: [
            GestureDetector(
              onTap: () =>
                  ref.read(postServiceProvider).toggleLike(p.id, uid),
              child: Row(children: [
                Icon(
                  isLiked ? Icons.favorite : Icons.favorite_border,
                  color: isLiked
                      ? Colors.redAccent
                      : AppColors.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text('${p.likes}',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
              ]),
            ),
            const SizedBox(width: 16),
            const Icon(Icons.location_on_outlined,
                size: 14, color: AppColors.textTertiary),
            const SizedBox(width: 4),
            Text(
                p.city.isNotEmpty
                    ? p.city
                    : p.address,
                style: const TextStyle(
                    color: AppColors.textTertiary, fontSize: 11)),
          ]),
        ),
      ]),
    );
  }
}
