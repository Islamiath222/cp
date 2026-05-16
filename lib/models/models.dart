enum UserRole { craftsman, customer, admin }

enum BookingStatus { pending, active, completed, cancelled }

enum PaymentStatus { pending, completed, failed }

enum PaymentMethod { mobileMoney, card, bankTransfer }

class AppUser {
  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final String? photoUrl;
  final String language;
  final String? locationName;
  final List<String> serviceAreas;
  final bool homeServiceAvailable;
  final bool realtimeTracking;
  final double ratingAverage;
  final int ratingCount;
  final int onboardingStep;
  final List<String> services;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.photoUrl,
    this.language = 'en',
    this.serviceAreas = const [],
    this.homeServiceAvailable = false,
    this.realtimeTracking = false,
    this.ratingAverage = 0.0,
    this.ratingCount = 0,
    this.locationName,
    this.onboardingStep = 0,
    this.services = const [],
  });

  factory AppUser.fromMap(Map<String, dynamic> map, String uid) {
    List<String> parseList(dynamic v) =>
        v is List ? List<String>.from(v) : [];

    return AppUser(
      uid: uid,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      role: map['role'] == 'craftsman' ? UserRole.craftsman : UserRole.customer,
      photoUrl: map['photo_url'] as String? ?? map['photoUrl'] as String?,
      language: map['language'] as String? ?? 'en',
      locationName: map['location_name'] as String? ?? map['locationName'] as String?,
      serviceAreas: parseList(map['service_areas'] ?? map['serviceAreas']),
      homeServiceAvailable: map['home_service_available'] as bool? ?? map['homeServiceAvailable'] as bool? ?? false,
      realtimeTracking: map['realtime_tracking'] as bool? ?? map['realtimeTracking'] as bool? ?? false,
      ratingAverage: (map['rating_average'] ?? map['ratingAverage'] ?? 0.0).toDouble(),
      ratingCount: (map['rating_count'] ?? map['ratingCount'] ?? 0) as int,
      onboardingStep: (map['onboarding_step'] ?? map['onboardingStep'] ?? 0) as int,
      services: parseList(map['skills'] ?? map['services']),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'role': role == UserRole.craftsman ? 'craftsman' : 'customer',
        'photo_url': photoUrl ?? '',
        'location_name': locationName ?? '',
        'rating_average': ratingAverage,
        'rating_count': ratingCount,
        'onboarding_step': onboardingStep,
        'skills': services,
      };

  AppUser copyWith({
    String? name,
    String? photoUrl,
    String? language,
    String? locationName,
    List<String>? serviceAreas,
    bool? homeServiceAvailable,
    bool? realtimeTracking,
    int? onboardingStep,
    List<String>? services,
  }) =>
      AppUser(
        uid: uid,
        email: email,
        role: role,
        name: name ?? this.name,
        photoUrl: photoUrl ?? this.photoUrl,
        language: language ?? this.language,
        locationName: locationName ?? this.locationName,
        serviceAreas: serviceAreas ?? this.serviceAreas,
        homeServiceAvailable: homeServiceAvailable ?? this.homeServiceAvailable,
        realtimeTracking: realtimeTracking ?? this.realtimeTracking,
        ratingAverage: ratingAverage,
        ratingCount: ratingCount,
        onboardingStep: onboardingStep ?? this.onboardingStep,
        services: services ?? this.services,
      );
}

class CraftsmanProfile {
  final String uid;
  final String name;
  final String specialty;
  final double rating;
  final double distanceKm;
  final bool homeService;
  final String? photoUrl;
  final List<String> serviceAreas;

  const CraftsmanProfile({
    required this.uid,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.distanceKm,
    required this.homeService,
    this.photoUrl,
    this.serviceAreas = const [],
  });
}

class ServiceModel {
  final String id;
  final String craftsmanId;
  final String title;
  final String description;
  final double price;
  final String category;
  final String serviceType;
  final List<String> areas;

  const ServiceModel({
    required this.id,
    required this.craftsmanId,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.serviceType,
    required this.areas,
  });
}

class BookingModel {
  final String id;
  final String customerId;
  final String craftsmanId;
  final String serviceTitle;
  final BookingStatus status;
  final double agreedPrice;
  final List<WorkUpdate> workUpdates;
  final DateTime createdAt;

  const BookingModel({
    required this.id,
    required this.customerId,
    required this.craftsmanId,
    required this.serviceTitle,
    required this.status,
    required this.agreedPrice,
    required this.workUpdates,
    required this.createdAt,
  });
}

class WorkUpdate {
  final String message;
  final String by;
  final DateTime timestamp;

  const WorkUpdate({
    required this.message,
    required this.by,
    required this.timestamp,
  });
}

class ChatMessage {
  final String id;
  final String senderId;
  final String text;
  final DateTime timestamp;
  final bool read;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.timestamp,
    required this.read,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> map, String id) {
    DateTime parseDate(dynamic v) {
      if (v is DateTime) return v;
      if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
      return DateTime.now();
    }

    return ChatMessage(
      id: id,
      senderId: map['sender_id'] as String? ?? map['senderId'] as String? ?? '',
      text: map['text'] as String? ?? '',
      timestamp: parseDate(map['created_at'] ?? map['timestamp']),
      read: map['is_read'] as bool? ?? map['read'] as bool? ?? false,
    );
  }
}

class ReviewModel {
  final String id;
  final String customerId;
  final String customerName;
  final String craftsmanId;
  final double rating;
  final String comment;
  final DateTime createdAt;

  const ReviewModel({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.craftsmanId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });
}

class NotificationModel {
  final String id;
  final String recipientId;
  final String actorId;
  final String type; // 'like' | 'save'
  final String postId;
  final String body;
  final bool isRead;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.recipientId,
    required this.actorId,
    required this.type,
    required this.postId,
    required this.body,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parseDate(dynamic v) {
      if (v is DateTime) return v;
      if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
      return DateTime.now();
    }

    return NotificationModel(
      id: id,
      recipientId: map['recipient_id'] as String? ?? '',
      actorId: map['actor_id'] as String? ?? '',
      type: map['type'] as String? ?? '',
      postId: map['post_id'] as String? ?? '',
      body: map['body'] as String? ?? '',
      isRead: map['is_read'] as bool? ?? false,
      createdAt: parseDate(map['created_at']),
    );
  }
}

// Accra areas list
const List<String> accraAreas = [
  'Accra Central',
  'Osu',
  'Tema',
  'Madina',
  'East Legon',
  'Labone',
  'Cantonments',
  'Adabraka',
  'Dansoman',
  'Achimota',
  'Spintex',
  'Airport Residential',
  'Dzorwulu',
  'North Kaneshie',
  'Labadi',
  'Teshie',
  'Legon',
  'Haatso',
  'Dome',
  'Weija',
];

const List<Map<String, String>> supportedLanguages = [
  {'code': 'en', 'name': 'English', 'native': 'English', 'flag': '🇬🇧'},
  {'code': 'fr', 'name': 'French', 'native': 'Français', 'flag': '🇫🇷'},
  {'code': 'es', 'name': 'Spanish', 'native': 'Español', 'flag': '🇪🇸'},
  {'code': 'de', 'name': 'German', 'native': 'Deutsch', 'flag': '🇩🇪'},
  {'code': 'ar', 'name': 'Arabic', 'native': 'العربية', 'flag': '🇸🇦'},
  {'code': 'zh', 'name': 'Chinese', 'native': '中文', 'flag': '🇨🇳'},
  {'code': 'it', 'name': 'Italian', 'native': 'Italiano', 'flag': '🇮🇹'},
  {'code': 'pt', 'name': 'Portuguese', 'native': 'Português', 'flag': '🇧🇷'},
  {'code': 'ak', 'name': 'Twi', 'native': 'Twi', 'flag': '🇬🇭'},
  {'code': 'ha', 'name': 'Hausa', 'native': 'Hausa', 'flag': '🇬🇭'},
];

const List<Map<String, dynamic>> serviceCategories = [
  {'label': 'Electrical', 'icon': 'bolt'},
  {'label': 'Plumbing', 'icon': 'faucet'},
  {'label': 'Painting', 'icon': 'paint_bucket'},
  {'label': 'Landscaping', 'icon': 'park'},
  {'label': 'Carpentry', 'icon': 'handyman'},
  {'label': 'Photography', 'icon': 'camera_alt'},
  {'label': 'Cleaning', 'icon': 'cleaning_services'},
  {'label': 'Moving', 'icon': 'local_shipping'},
  {'label': 'Security', 'icon': 'security'},
];
