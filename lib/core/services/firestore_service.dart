import '../../models/models.dart';
import 'supabase_service.dart';

class FirestoreService {
  FirestoreService();

  Future<AppUser?> getUser(String uid) async {
    final row = await supabase
        .from('users')
        .select()
        .eq('id', uid)
        .maybeSingle();
    if (row == null) return null;
    return AppUser.fromMap(row, uid);
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) =>
      supabase.from('users').update(data).eq('id', uid);

  Future<List<AppUser>> getCraftsmenByArea(String area) async {
    final rows = await supabase
        .from('users')
        .select()
        .eq('role', 'craftsman')
        .filter('service_areas', 'cs', '["$area"]');
    return rows.map((r) => AppUser.fromMap(r, r['id'] as String)).toList();
  }

  Stream<List<BookingModel>> customerBookingsStream(String customerId) {
    return supabase
        .from('bookings')
        .stream(primaryKey: ['id'])
        .eq('customer_id', customerId)
        .map((rows) {
          final list = rows.map(_bookingFromRow).toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  Stream<List<BookingModel>> craftsmanBookingsStream(String craftsmanId) {
    return supabase
        .from('bookings')
        .stream(primaryKey: ['id'])
        .eq('craftsman_id', craftsmanId)
        .map((rows) {
          final list = rows.map(_bookingFromRow).toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  Future<String> createBooking(BookingModel booking) async {
    final result = await supabase.from('bookings').insert({
      'customer_id': booking.customerId,
      'craftsman_id': booking.craftsmanId,
      'service_title': booking.serviceTitle,
      'status': booking.status.name,
      'agreed_price': booking.agreedPrice,
      'work_updates': [],
    }).select('id').single();
    return result['id'] as String;
  }

  Future<void> updateBookingStatus(String bookingId, BookingStatus status) =>
      supabase
          .from('bookings')
          .update({'status': status.name})
          .eq('id', bookingId);

  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String text,
  }) =>
      supabase.from('messages').insert({
        'chat_id': chatId,
        'sender_id': senderId,
        'sender_name': '',
        'text': text,
      });

  Stream<List<ReviewModel>> craftsmanReviewsStream(String craftsmanId) {
    return supabase
        .from('reviews')
        .stream(primaryKey: ['id'])
        .eq('craftsman_id', craftsmanId)
        .map((rows) {
          final list = rows
              .map((r) => ReviewModel(
                    id: r['id'] as String,
                    customerId: r['customer_id'] as String,
                    customerName: r['customer_name'] as String,
                    craftsmanId: r['craftsman_id'] as String,
                    rating: (r['rating'] as num).toDouble(),
                    comment: r['comment'] as String? ?? '',
                    createdAt: DateTime.tryParse(r['created_at'] as String? ?? '') ?? DateTime.now(),
                  ))
              .toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  Future<void> submitReview({
    required String bookingId,
    required String customerId,
    required String customerName,
    required String craftsmanId,
    required double rating,
    required String comment,
  }) async {
    await supabase.from('reviews').insert({
      'customer_id': customerId,
      'customer_name': customerName,
      'craftsman_id': craftsmanId,
      'rating': rating,
      'comment': comment,
    });

    final rows = await supabase
        .from('reviews')
        .select('rating')
        .eq('craftsman_id', craftsmanId);
    final ratings = rows.map((r) => (r['rating'] as num).toDouble()).toList();
    final avg = ratings.reduce((a, b) => a + b) / ratings.length;
    await supabase.from('users').update({
      'rating_average': avg,
      'rating_count': ratings.length,
    }).eq('id', craftsmanId);
  }

  BookingModel _bookingFromRow(Map<String, dynamic> r) {
    final updates = (r['work_updates'] as List? ?? [])
        .map((u) => WorkUpdate(
              message: u['message'] as String? ?? '',
              by: u['by'] as String? ?? '',
              timestamp:
                  DateTime.tryParse(u['timestamp'] as String? ?? '') ?? DateTime.now(),
            ))
        .toList();
    return BookingModel(
      id: r['id'] as String,
      customerId: r['customer_id'] as String,
      craftsmanId: r['craftsman_id'] as String,
      serviceTitle: r['service_title'] as String? ?? '',
      status: BookingStatus.values.firstWhere(
          (s) => s.name == r['status'],
          orElse: () => BookingStatus.pending),
      agreedPrice: (r['agreed_price'] as num?)?.toDouble() ?? 0,
      workUpdates: updates,
      createdAt:
          DateTime.tryParse(r['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
