import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/models.dart';
import '../../models/post_model.dart';

import 'auth_service.dart';
import 'firestore_service.dart';
import 'location_service.dart';
import 'post_service.dart';



// ── Auth ──────────────────────────────────────────────────────────────────────
final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(
    FirebaseAuth.instance,
    FirebaseFirestore.instance,
  ),
);

final firebaseAuthStateProvider =
    StreamProvider<User?>(
  (ref) => FirebaseAuth.instance.authStateChanges(),
);

final currentUserProvider =
    FutureProvider<AppUser?>((ref) async {
  final auth = ref.watch(firebaseAuthStateProvider);

  return auth.when(
    data: (user) async {
      if (user == null) return null;

      return ref
          .read(firestoreServiceProvider)
          .getUser(user.uid);
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

// ── Firestore ─────────────────────────────────────────────────────────────────
final firestoreServiceProvider =
    Provider<FirestoreService>(
  (ref) => FirestoreService(
    FirebaseFirestore.instance,
  ),
);

// ── Post ──────────────────────────────────────────────────────────────────────
// ... existing imports ...

// ── Post ──────────────────────────────────────────────────────────────────────
final postServiceProvider = Provider<PostService>((ref) {
  return PostService();
});

// FIX: Ensure this is watching the service and calling the Stream method
final postsStreamProvider = StreamProvider<List<PostModel>>((ref) {
  final svc = ref.watch(postServiceProvider);
  return svc.getPosts(); // Now matches Stream<List<PostModel>>
});

// NEW: Real-time Location-based provider for the Customer Dashboard
final nearbyPostsProvider = StreamProvider.family<List<PostModel>, String>((ref, city) {
  final svc = ref.watch(postServiceProvider);
  return svc.getNearbyPostsStream(city);
});

final craftsmanPostsProvider = StreamProvider.family<List<PostModel>, String>((ref, uid) {
  final svc = ref.watch(postServiceProvider); // Use watch for reactive updates
  return svc.getCraftsmanPostsStream(uid);
});

final savedPostsProvider = StreamProvider.family<List<PostModel>, String>((ref, uid) {
  final svc = ref.watch(postServiceProvider);
  return svc.getSavedPostsStream(uid); // This now returns the correct List<PostModel> type
});

// ... rest of your providers ...

// ── Location ──────────────────────────────────────────────────────────────────
final locationServiceProvider =
    Provider<LocationService>(
  (ref) => LocationService(),
);

// ── Role ──────────────────────────────────────────────────────────────────────
final selectedRoleProvider =
    StateProvider<UserRole?>((ref) => null);

final appUserProvider =
    StateProvider<AppUser?>((ref) => null);

final selectedLanguageProvider =
    StateProvider<String>((ref) => 'en');

// ── Bookings ──────────────────────────────────────────────────────────────────
final customerBookingsProvider =
    StreamProvider.family<List<BookingModel>, String>(
  (ref, customerId) {
    return ref
        .read(firestoreServiceProvider)
        .customerBookingsStream(customerId);
  },
);

final craftsmanBookingsProvider =
    StreamProvider.family<List<BookingModel>, String>(
  (ref, craftsmanId) {
    return ref
        .read(firestoreServiceProvider)
        .craftsmanBookingsStream(craftsmanId);
  },
);

// ── Chat ──────────────────────────────────────────────────────────────────────
final chatMessagesProvider =
    StreamProvider.family<List<ChatMessage>, String>(
  (ref, chatId) {
    return FirebaseFirestore.instance
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp')
        .snapshots()
        .map(
          (s) => s.docs
              .map(
                (d) => ChatMessage.fromMap(
                  d.data(),
                  d.id,
                ),
              )
              .toList(),
        );
  },
);

// ── Reviews ───────────────────────────────────────────────────────────────────
final craftsmanReviewsProvider =
    StreamProvider.family<List<ReviewModel>, String>(
  (ref, craftsmanId) {
    return ref
        .read(firestoreServiceProvider)
        .craftsmanReviewsStream(craftsmanId);
  },
);

// ── Misc ──────────────────────────────────────────────────────────────────────
final paymentAmountProvider =
    StateProvider<double>((ref) => 0.0);

final selectedPaymentMethodProvider =
    StateProvider<PaymentMethod>(
  (ref) => PaymentMethod.mobileMoney,
);