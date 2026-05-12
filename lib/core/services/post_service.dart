import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../../models/post_model.dart';

class PostService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // 1. CREATE POST (Real-time with device files)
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
    required List<File> imageFiles,
  }) async {
    try {
      final postId = const Uuid().v4();
      List<String> imageUrls = [];

      for (File image in imageFiles) {
        final ref = _storage
            .ref()
            .child('posts')
            .child(postId)
            .child('${DateTime.now().millisecondsSinceEpoch}.jpg');

        await ref.putFile(image);
        final url = await ref.getDownloadURL();
        imageUrls.add(url);
      }

      final post = PostModel(
        id: postId,
        craftsmanId: craftsmanId,
        craftsmanName: craftsmanName,
        craftsmanImage: craftsmanImage,
        craftType: craftType,
        title: title,
        caption: caption,
        imageUrls: imageUrls,
        videoUrls: [],
        likes: [],
        saves: [],
        latitude: latitude,
        longitude: longitude,
        address: address,
        city: city,
        createdAt: Timestamp.now(),
      );

      await _firestore.collection('posts').doc(postId).set(post.toMap());
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // This replaces the Future<List<PostModel>> getPosts() method
Stream<List<PostModel>> getPosts() {
  return _firestore
      .collection('posts')
      .orderBy('createdAt', descending: true)
      .snapshots() // This makes it real-time
      .map((snapshot) => snapshot.docs
          .map((doc) => PostModel.fromMap(
               doc.data(),
                doc.id,
              ))
          .toList());
}

  // 3. GET CRAFTSMAN POSTS (Fixed Duplicate & Return Type)
  Stream<List<PostModel>> getCraftsmanPostsStream(String uid) {
    return _firestore
        .collection('posts')
        .where('craftsmanId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PostModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // 4. LOCATION-BASED FEED (Real-time for Customers)
  Stream<List<PostModel>> getNearbyPostsStream(String city) {
    return _firestore
        .collection('posts')
        .where('city', isEqualTo: city) // Filters by the user's city
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PostModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // 5. SAVED POSTS (Fixed Type Mismatch for providers.dart)
  Stream<List<PostModel>> getSavedPostsStream(String uid) {
    return _firestore
        .collection('saved_posts')
        .doc(uid)
        .collection('posts')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PostModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // 6. INTERACTIONS (Likes & Saves)
  Future<void> toggleLikePost(String postId, String uid, bool isLiked) async {
    final ref = _firestore.collection('posts').doc(postId);
    if (isLiked) {
      await ref.update({'likes': FieldValue.arrayRemove([uid])});
    } else {
      await ref.update({'likes': FieldValue.arrayUnion([uid])});
    }
  }

  Future<void> savePost(PostModel post, String uid) async {
    await _firestore
        .collection('saved_posts')
        .doc(uid)
        .collection('posts')
        .doc(post.id)
        .set(post.toMap());
  }
  Future<void> toggleLike(String postId, String userId) async {
  final ref = _firestore.collection('posts').doc(postId);
  await _firestore.runTransaction((tx) async {
    final snap = await tx.get(ref);
    if (!snap.exists) return;
    final likes = List<String>.from(snap['likes'] ?? []);
    likes.contains(userId) ? likes.remove(userId) : likes.add(userId);
    tx.update(ref, {'likes': likes});
  });
}

Future<void> toggleSave(String postId, String userId) async {
  final ref = _firestore.collection('posts').doc(postId);
  await _firestore.runTransaction((tx) async {
    final snap = await tx.get(ref);
    if (!snap.exists) return;
    final saves = List<String>.from(snap['saves'] ?? []);
    saves.contains(userId) ? saves.remove(userId) : saves.add(userId);
    tx.update(ref, {'saves': saves});
  });
}
}