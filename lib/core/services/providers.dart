import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/models.dart';
import '../../models/post_model.dart';
import 'supabase_service.dart';

import 'auth_service.dart';
import 'chat_service.dart';
import 'firestore_service.dart';
import 'location_service.dart';
import 'post_service.dart';

// ── Auth ──────────────────────────────────────────────────────────────────────
final authServiceProvider = Provider<AuthService>((_) => AuthService());

final supabaseAuthStateProvider = StreamProvider<AuthState>(
  (_) => supabase.auth.onAuthStateChange,
);

final currentUserProvider = FutureProvider<AppUser?>((ref) async {
  ref.watch(supabaseAuthStateProvider);
  final user = supabase.auth.currentUser;
  if (user == null) return null;
  final row = await supabase
      .from('users')
      .select()
      .eq('id', user.id)
      .maybeSingle();
  if (row == null) return null;
  return AppUser.fromMap(row, user.id);
});

// ── Firestore / DB ────────────────────────────────────────────────────────────
final firestoreServiceProvider = Provider<FirestoreService>(
  (_) => FirestoreService(),
);

// ── Post ──────────────────────────────────────────────────────────────────────
final postServiceProvider = Provider<PostService>((_) => PostService());

final postsStreamProvider = StreamProvider<List<PostModel>>((ref) {
  return ref.watch(postServiceProvider).getPosts();
});

final nearbyPostsProvider =
    StreamProvider.family<List<PostModel>, String>((ref, city) {
  return ref.watch(postServiceProvider).getNearbyPostsStream(city);
});

final craftsmanPostsProvider =
    StreamProvider.family<List<PostModel>, String>((ref, uid) {
  return ref.watch(postServiceProvider).getCraftsmanPostsStream(uid);
});

final savedPostsProvider =
    StreamProvider.family<List<PostModel>, String>((ref, uid) {
  return ref.watch(postServiceProvider).getSavedPostsStream(uid);
});

// ── Location ──────────────────────────────────────────────────────────────────
final locationServiceProvider = Provider<LocationService>(
  (_) => LocationService(),
);

// ── Role ──────────────────────────────────────────────────────────────────────
final selectedRoleProvider = StateProvider<UserRole?>((ref) => null);
final appUserProvider = StateProvider<AppUser?>((ref) => null);
final selectedLanguageProvider = StateProvider<String>((ref) => 'en');

// ── Bookings ──────────────────────────────────────────────────────────────────
final customerBookingsProvider =
    StreamProvider.family<List<BookingModel>, String>((ref, customerId) {
  return ref.read(firestoreServiceProvider).customerBookingsStream(customerId);
});

final craftsmanBookingsProvider =
    StreamProvider.family<List<BookingModel>, String>((ref, craftsmanId) {
  return ref.read(firestoreServiceProvider).craftsmanBookingsStream(craftsmanId);
});

// ── Chat ──────────────────────────────────────────────────────────────────────
final chatServiceProvider = Provider<ChatService>((_) => ChatService());

final chatMessagesProvider =
    StreamProvider.family<List<ChatMessage>, String>((ref, chatId) {
  return supabase
      .from('messages')
      .stream(primaryKey: ['id'])
      .eq('chat_id', chatId)
      .order('created_at')
      .map((rows) =>
          rows.map((r) => ChatMessage.fromMap(r, r['id'] as String)).toList());
});

// ── Reviews ───────────────────────────────────────────────────────────────────
final craftsmanReviewsProvider =
    StreamProvider.family<List<ReviewModel>, String>((ref, craftsmanId) {
  return ref.read(firestoreServiceProvider).craftsmanReviewsStream(craftsmanId);
});

// ── Notifications ─────────────────────────────────────────────────────────────
final notificationsProvider =
    StreamProvider.family<List<NotificationModel>, String>((ref, uid) {
  return supabase
      .from('notifications')
      .stream(primaryKey: ['id'])
      .eq('recipient_id', uid)
      .order('created_at', ascending: false)
      .map((rows) => rows
          .map((r) => NotificationModel.fromMap(r, r['id'] as String))
          .toList());
});

// ── Misc ──────────────────────────────────────────────────────────────────────
final paymentAmountProvider = StateProvider<double>((ref) => 0.0);

final selectedPaymentMethodProvider = StateProvider<PaymentMethod>(
  (ref) => PaymentMethod.mobileMoney,
);
