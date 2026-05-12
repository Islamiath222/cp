import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/models.dart';

class FirestoreService {
  final FirebaseFirestore _db;
  FirestoreService(this._db);

  // ── Users ────────────────────────────────────────────────────────────────
  Future<AppUser?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return AppUser.fromMap(doc.data()!, doc.id);
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) =>
      _db.collection('users').doc(uid).update(data);

  Future<List<AppUser>> getCraftsmenByArea(String area) async {
    final snap = await _db
        .collection('users')
        .where('role', isEqualTo: 'craftsman')
        .where('serviceAreas', arrayContains: area)
        .get();
    return snap.docs.map((d) => AppUser.fromMap(d.data(), d.id)).toList();
  }

  // ── Bookings ─────────────────────────────────────────────────────────────
  Stream<List<BookingModel>> customerBookingsStream(String customerId) =>
      _db
          .collection('bookings')
          .where('customerId', isEqualTo: customerId)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snap) => snap.docs.map((d) => _bookingFromDoc(d)).toList());

  Stream<List<BookingModel>> craftsmanBookingsStream(String craftsmanId) =>
      _db
          .collection('bookings')
          .where('craftsmanId', isEqualTo: craftsmanId)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snap) => snap.docs.map((d) => _bookingFromDoc(d)).toList());

  Future<String> createBooking(BookingModel booking) async {
    final ref = _db.collection('bookings').doc();
    await ref.set({
      'customerId': booking.customerId,
      'craftsmanId': booking.craftsmanId,
      'serviceTitle': booking.serviceTitle,
      'status': booking.status.name,
      'agreedPrice': booking.agreedPrice,
      'workUpdates': [],
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> addWorkUpdate(String bookingId, WorkUpdate update) =>
      _db.collection('bookings').doc(bookingId).update({
        'workUpdates': FieldValue.arrayUnion([
          {
            'message': update.message,
            'by': update.by,
            'timestamp': update.timestamp.toIso8601String(),
          }
        ])
      });

  Future<void> updateBookingStatus(String bookingId, BookingStatus status) =>
      _db.collection('bookings').doc(bookingId).update({'status': status.name});

  // ── Payments ──────────────────────────────────────────────────────────────
  Future<String> createPayment({
    required String bookingId,
    required String customerId,
    required String craftsmanId,
    required double amount,
    required double platformFee,
    required PaymentMethod method,
  }) async {
    final ref = _db.collection('payments').doc();
    await ref.set({
      'bookingId': bookingId,
      'customerId': customerId,
      'craftsmanId': craftsmanId,
      'amount': amount,
      'platformFee': platformFee,
      'total': amount + platformFee,
      'method': method.name,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> updatePaymentStatus(String paymentId, PaymentStatus status) =>
      _db.collection('payments').doc(paymentId).update({
        'status': status.name,
        'paidAt': status == PaymentStatus.completed
            ? FieldValue.serverTimestamp()
            : null,
      });

  // ── Chat ──────────────────────────────────────────────────────────────────
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String text,
  }) =>
      _db.collection('chats').doc(chatId).collection('messages').add({
        'senderId': senderId,
        'text': text,
        'timestamp': FieldValue.serverTimestamp(),
        'read': false,
      });

  // ── Reviews ───────────────────────────────────────────────────────────────
  Stream<List<ReviewModel>> craftsmanReviewsStream(String craftsmanId) =>
      _db
          .collection('reviews')
          .where('craftsmanId', isEqualTo: craftsmanId)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snap) => snap.docs
              .map((d) => ReviewModel(
                    id: d.id,
                    customerId: d['customerId'],
                    customerName: d['customerName'],
                    craftsmanId: d['craftsmanId'],
                    rating: (d['rating'] as num).toDouble(),
                    comment: d['comment'],
                    createdAt: (d['createdAt'] as Timestamp).toDate(),
                  ))
              .toList());

  Future<void> submitReview({
    required String bookingId,
    required String customerId,
    required String customerName,
    required String craftsmanId,
    required double rating,
    required String comment,
  }) async {
    final ref = _db.collection('reviews').doc();
    await ref.set({
      'bookingId': bookingId,
      'customerId': customerId,
      'customerName': customerName,
      'craftsmanId': craftsmanId,
      'rating': rating,
      'comment': comment,
      'createdAt': FieldValue.serverTimestamp(),
    });
    // Update craftsman avg rating
    final reviews = await _db
        .collection('reviews')
        .where('craftsmanId', isEqualTo: craftsmanId)
        .get();
    final ratings = reviews.docs
        .map((d) => (d['rating'] as num).toDouble())
        .toList();
    final avg = ratings.reduce((a, b) => a + b) / ratings.length;
    await _db.collection('users').doc(craftsmanId).update({
      'ratingAverage': avg,
      'ratingCount': ratings.length,
    });
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  BookingModel _bookingFromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    final updates = (d['workUpdates'] as List? ?? []).map((u) => WorkUpdate(
          message: u['message'],
          by: u['by'],
          timestamp: DateTime.tryParse(u['timestamp'] ?? '') ?? DateTime.now(),
        )).toList();
    return BookingModel(
      id: doc.id,
      customerId: d['customerId'],
      craftsmanId: d['craftsmanId'],
      serviceTitle: d['serviceTitle'],
      status: BookingStatus.values.firstWhere(
          (s) => s.name == d['status'],
          orElse: () => BookingStatus.pending),
      agreedPrice: (d['agreedPrice'] as num).toDouble(),
      workUpdates: updates,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
