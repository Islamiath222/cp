import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../core/services/providers.dart';
import '../../models/post_model.dart';
import '../../core/theme/app_theme.dart';

class PostCard extends ConsumerWidget {
  final PostModel post;
  final String currentUserId;
  final VoidCallback onCraftsmanTap;
  final VoidCallback onMessageTap;

  const PostCard({
    super.key,
    required this.post,
    required this.currentUserId,
    required this.onCraftsmanTap,
    required this.onMessageTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postService = ref.read(postServiceProvider);
    final isLiked = post.likes.contains(currentUserId);
    final isSaved = post.saves.contains(currentUserId);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Craftsman header
          InkWell(
            onTap: onCraftsmanTap,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.pinkSoft,
                    backgroundImage: post.craftsmanImage.isNotEmpty
                        ? CachedNetworkImageProvider(post.craftsmanImage)
                        : null,
                    child: post.craftsmanImage.isEmpty
                        ? Text(
                            post.craftsmanName.substring(0, 1).toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.pink,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.craftsmanName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.pinkSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                post.craftType,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.pink,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.location_on,
                                size: 12, color: AppColors.textSecondary),
                            Flexible(
                              child: Text(
                                post.city,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Text(
                    timeago.format(post.createdAt.toDate()),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Post images
          if (post.imageUrls.isNotEmpty)
            SizedBox(
              height: 220,
              child: PageView.builder(
                itemCount: post.imageUrls.length,
                itemBuilder: (context, index) {
                  return CachedNetworkImage(
                    imageUrl: post.imageUrls[index],
                    fit: BoxFit.cover,
                    placeholder: (_, _) => Container(
                      color: AppColors.border,
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (_, _, _) => Container(
                      color: AppColors.border,
                      child: const Icon(Icons.image_not_supported, size: 48),
                    ),
                  );
                },
              ),
            ),

          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  post.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),

                
                const Divider(height: 16),

                // Actions row
                Row(
                  children: [
                    _ActionButton(
                      icon: isLiked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isLiked ? Colors.red : AppColors.textSecondary,
                      label: '${post.likes.length}',
                      onTap: () =>
                          postService.toggleLikePost(post.id, currentUserId, isLiked),
                    ),
                    const SizedBox(width: 8),
                    _ActionButton(
                      icon: isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color:
                          isSaved ? AppColors.pink : AppColors.textSecondary,
                      label: 'Save',
                      onTap: () =>
                          postService.savePost(post, currentUserId),
                    ),
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: onMessageTap,
                      icon: const Icon(Icons.chat_bubble_outline, size: 16),
                      label: const Text('Message'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.pink,
                        foregroundColor: Colors.white,
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        textStyle: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: color, fontSize: 13)),
        ],
      ),
    );
  }
}