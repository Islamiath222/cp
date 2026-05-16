import 'dart:io';
import 'dart:typed_data';
import '../../models/post_model.dart';
import 'supabase_service.dart';

class PostService {
  Stream<List<PostModel>> getPosts() {
    return supabase
        .from('posts')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows.map((r) => PostModel.fromMap(r, r['id'] as String)).toList());
  }

  Stream<List<PostModel>> getCraftsmanPostsStream(String uid) {
    return supabase
        .from('posts')
        .stream(primaryKey: ['id'])
        .eq('craftsman_id', uid)
        .map((rows) {
          final posts = rows.map((r) => PostModel.fromMap(r, r['id'] as String)).toList();
          posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return posts;
        });
  }

  Stream<List<PostModel>> getNearbyPostsStream(String city) {
    return supabase
        .from('posts')
        .stream(primaryKey: ['id'])
        .eq('city', city)
        .order('created_at', ascending: false)
        .map((rows) => rows.map((r) => PostModel.fromMap(r, r['id'] as String)).toList());
  }

  Stream<List<PostModel>> getSavedPostsStream(String uid) {
    return supabase
        .from('posts')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows
            .where((r) {
              final saves = r['saves'];
              return saves is List && saves.contains(uid);
            })
            .map((r) => PostModel.fromMap(r, r['id'] as String))
            .toList());
  }

  Future<String?> createPost({
    required String craftsmanId,
    required String craftsmanName,
    required String craftsmanImage,
    required String craftType,
    required String title,
    required String caption,
    required double latitude,
    required double longitude,
    required String address,
    required String city,
    List<File> imageFiles = const [],
    List<Uint8List> webImageBytes = const [],
  }) async {
    try {
      final imageUrls = <String>[];
      for (final file in imageFiles) {
        final ts = DateTime.now().millisecondsSinceEpoch;
        final path = '$craftsmanId/$ts.jpg';
        await supabase.storage.from('posts').upload(path, file);
        imageUrls.add(supabase.storage.from('posts').getPublicUrl(path));
      }
      for (final bytes in webImageBytes) {
        final ts = DateTime.now().millisecondsSinceEpoch;
        final path = '$craftsmanId/$ts.jpg';
        await supabase.storage.from('posts').uploadBinary(path, bytes);
        imageUrls.add(supabase.storage.from('posts').getPublicUrl(path));
      }

      await supabase.from('posts').insert({
        'craftsman_id': craftsmanId,
        'craftsman_name': craftsmanName,
        'craftsman_image': craftsmanImage,
        'craft_type': craftType,
        'title': title,
        'caption': caption,
        'image_urls': imageUrls,
        'video_urls': <String>[],
        'likes': <String>[],
        'saves': <String>[],
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
        'city': city,
      });
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> createPostWithMedia({
    required String craftsmanId,
    required String craftsmanName,
    required String craftsmanImage,
    required String craftType,
    required String caption,
    required List<File> imageFiles,
    required List<File> videoFiles,
    String city = '',
    String address = '',
  }) async {
    try {
      final imageUrls = <String>[];
      final videoUrls = <String>[];

      for (final file in imageFiles) {
        final ts = DateTime.now().millisecondsSinceEpoch;
        final path = '$craftsmanId/${ts}_img.jpg';
        await supabase.storage.from('posts').upload(path, file);
        imageUrls.add(supabase.storage.from('posts').getPublicUrl(path));
      }
      for (final file in videoFiles) {
        final ts = DateTime.now().millisecondsSinceEpoch;
        final path = '$craftsmanId/${ts}_vid.mp4';
        await supabase.storage.from('posts').upload(path, file);
        videoUrls.add(supabase.storage.from('posts').getPublicUrl(path));
      }

      await supabase.from('posts').insert({
        'craftsman_id': craftsmanId,
        'craftsman_name': craftsmanName,
        'craftsman_image': craftsmanImage,
        'craft_type': craftType,
        'title': '',
        'caption': caption,
        'image_urls': imageUrls,
        'video_urls': videoUrls,
        'likes': <String>[],
        'saves': <String>[],
        'latitude': 0.0,
        'longitude': 0.0,
        'address': address,
        'city': city,
      });
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> toggleLike(String postId, String userId) async {
    final row = await supabase
        .from('posts')
        .select('likes, craftsman_id, title')
        .eq('id', postId)
        .maybeSingle();
    if (row == null) return;
    final likes = List<String>.from(row['likes'] as List? ?? []);
    final wasLiked = likes.contains(userId);
    wasLiked ? likes.remove(userId) : likes.add(userId);
    await supabase.from('posts').update({'likes': likes}).eq('id', postId);

    // Notify craftsman when someone likes (not when unliking, not self-like)
    final craftsmanId = row['craftsman_id'] as String?;
    if (!wasLiked && craftsmanId != null && craftsmanId != userId) {
      await _sendNotification(
        recipientId: craftsmanId,
        actorId: userId,
        type: 'like',
        postId: postId,
        postTitle: row['title'] as String? ?? '',
      );
    }
  }

  Future<void> toggleSave(String postId, String userId) async {
    final row = await supabase
        .from('posts')
        .select('saves, craftsman_id, title')
        .eq('id', postId)
        .maybeSingle();
    if (row == null) return;
    final saves = List<String>.from(row['saves'] as List? ?? []);
    final wasSaved = saves.contains(userId);
    wasSaved ? saves.remove(userId) : saves.add(userId);
    await supabase.from('posts').update({'saves': saves}).eq('id', postId);

    // Notify craftsman when someone saves (not when unsaving, not self-save)
    final craftsmanId = row['craftsman_id'] as String?;
    if (!wasSaved && craftsmanId != null && craftsmanId != userId) {
      await _sendNotification(
        recipientId: craftsmanId,
        actorId: userId,
        type: 'save',
        postId: postId,
        postTitle: row['title'] as String? ?? '',
      );
    }
  }

  Future<void> _sendNotification({
    required String recipientId,
    required String actorId,
    required String type,
    required String postId,
    required String postTitle,
  }) async {
    try {
      // Fetch actor name from users table
      final actorRow = await supabase
          .from('users')
          .select('name')
          .eq('id', actorId)
          .maybeSingle();
      final actorName = actorRow?['name'] as String? ?? 'Someone';
      final body = type == 'like'
          ? '$actorName liked your post "$postTitle"'
          : '$actorName saved your post "$postTitle"';
      await supabase.from('notifications').insert({
        'recipient_id': recipientId,
        'actor_id': actorId,
        'type': type,
        'post_id': postId,
        'body': body,
        'is_read': false,
      });
    } catch (_) {
      // Notification failure is non-fatal
    }
  }

  Future<void> toggleLikePost(String postId, String uid, bool isLiked) =>
      toggleLike(postId, uid);

  Future<void> savePost(PostModel post, String uid) =>
      toggleSave(post.id, uid);
}
