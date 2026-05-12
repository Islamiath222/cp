import 'package:cloud_firestore/cloud_firestore.dart';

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
  final GeoPoint? baseLocation;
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
  this.baseLocation,
  this.serviceAreas = const [],
  this.homeServiceAvailable = false,
  this.realtimeTracking = false,
  this.ratingAverage = 0.0,
  this.ratingCount = 0,
  this.locationName,
  this.onboardingStep = 0, // ✅ ADD THIS
  this.services = const [],
});
  factory AppUser.fromMap(Map<String, dynamic> map, String uid) => AppUser(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] == 'craftsman'
          ? UserRole.craftsman
          : UserRole.customer,
      photoUrl: map['photoUrl'],
      language: map['language'] ?? 'en',
      locationName: map['locationName'], // 👈 ADD THIS
      baseLocation: map['baseLocation'],
      serviceAreas: List<String>.from(map['serviceAreas'] ?? []),
      homeServiceAvailable: map['homeServiceAvailable'] ?? false,
      realtimeTracking: map['realtimeTracking'] ?? false,
      ratingAverage: (map['ratingAverage'] ?? 0.0).toDouble(),
      ratingCount: map['ratingCount'] ?? 0,
      onboardingStep: map['onboardingStep'] ?? 0, // ✅ ADD THIS LINE
    );

  Map<String, dynamic> toMap() => {
      'name': name,
      'email': email,
      'role': role == UserRole.craftsman ? 'craftsman' : 'customer',
      'photoUrl': photoUrl,
      'language': language,
      'locationName': locationName, // 👈 ADD THIS
      'baseLocation': baseLocation,
      'serviceAreas': serviceAreas,
      'homeServiceAvailable': homeServiceAvailable,
      'realtimeTracking': realtimeTracking,
      'ratingAverage': ratingAverage,
      'ratingCount': ratingCount,
      'onboardingStep': onboardingStep,
    };

  AppUser copyWith({
    String? name,
    String? photoUrl,
    String? language,
    GeoPoint? baseLocation,
    List<String>? serviceAreas,
    bool? homeServiceAvailable,
    bool? realtimeTracking,
    int? onboardingStep,
  }) =>
      AppUser(
        uid: uid,
        email: email,
        role: role,
        name: name ?? this.name,
        photoUrl: photoUrl ?? this.photoUrl,
        language: language ?? this.language,
        baseLocation: baseLocation ?? this.baseLocation,
        serviceAreas: serviceAreas ?? this.serviceAreas,
        homeServiceAvailable: homeServiceAvailable ?? this.homeServiceAvailable,
        realtimeTracking: realtimeTracking ?? this.realtimeTracking,
        ratingAverage: ratingAverage,
        ratingCount: ratingCount,
        onboardingStep: onboardingStep ?? this.onboardingStep,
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

  factory ChatMessage.fromMap(Map<String, dynamic> map, String id) =>
      ChatMessage(
        id: id,
        senderId: map['senderId'] ?? '',
        text: map['text'] ?? '',
        timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
        read: map['read'] ?? false,
      );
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
