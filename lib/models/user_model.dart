import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? phone;
  final String role; // 'customer', 'craftsman', 'admin'
  final String? photoUrl;
  final String? bio;
  final LocationData? location;
  final DateTime createdAt;
  final bool isVerified;
  final bool isActive;

  // Craftsman-specific fields
  final String? craftType;
  final String? specialization;
  final double? hourlyRate;
  final List<String>? skills;
  final double? rating;
  final int? reviewCount;
  final int? completedJobs;
  final bool? isAvailable;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    this.photoUrl,
    this.bio,
    this.location,
    required this.createdAt,
    this.isVerified = false,
    this.isActive = true,
    this.craftType,
    this.specialization,
    this.hourlyRate,
    this.skills,
    this.rating,
    this.reviewCount,
    this.completedJobs,
    this.isAvailable,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone ?? '',
      'role': role,
      'photoUrl': photoUrl ?? '',
      'bio': bio ?? '',
      'location': location?.toMap(),
      'createdAt': Timestamp.fromDate(createdAt),
      'isVerified': isVerified,
      'isActive': isActive,
      'craftType': craftType,
      'specialization': specialization,
      'hourlyRate': hourlyRate,
      'skills': skills,
      'rating': rating ?? 0.0,
      'reviewCount': reviewCount ?? 0,
      'completedJobs': completedJobs ?? 0,
      'isAvailable': isAvailable ?? true,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    final photoUrl = map['photoUrl'] as String? ?? map['profileImageUrl'] as String?;
    final craftType = map['craftType'] as String? ?? map['craft'] as String?;
    final completedJobs = ((map['completedJobs'] ?? map['jobsCompleted'] ?? 0) as num).toInt();

    return UserModel(
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String?,
      role: map['role'] as String? ?? 'customer',
      photoUrl: (photoUrl?.isNotEmpty == true) ? photoUrl : null,
      bio: map['bio'] as String?,
      location: map['location'] != null
          ? LocationData.fromMap(Map<String, dynamic>.from(map['location']))
          : null,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      isVerified: map['isVerified'] as bool? ?? false,
      isActive: map['isActive'] as bool? ?? true,
      craftType: craftType,
      specialization: map['specialization'] as String?,
      hourlyRate: (map['hourlyRate'] as num?)?.toDouble(),
      skills: map['skills'] != null ? List<String>.from(map['skills'] as List) : null,
      rating: (map['rating'] as num?)?.toDouble(),
      reviewCount: (map['reviewCount'] as num?)?.toInt(),
      completedJobs: completedJobs,
      isAvailable: map['isAvailable'] as bool?,
    );
  }

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return UserModel.fromMap({...data, 'uid': doc.id});
  }

  UserModel copyWith({
    String? name,
    String? phone,
    String? photoUrl,
    String? bio,
    LocationData? location,
    String? craftType,
    String? specialization,
    double? hourlyRate,
    List<String>? skills,
    bool? isAvailable,
    bool? isVerified,
    bool? isActive,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      role: role,
      photoUrl: photoUrl ?? this.photoUrl,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      createdAt: createdAt,
      isVerified: isVerified ?? this.isVerified,
      isActive: isActive ?? this.isActive,
      craftType: craftType ?? this.craftType,
      specialization: specialization ?? this.specialization,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      skills: skills ?? this.skills,
      rating: rating,
      reviewCount: reviewCount,
      completedJobs: completedJobs,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}

class LocationData {
  final double latitude;
  final double longitude;
  final String address;
  final String city;
  final String country;

  LocationData({
    required this.latitude,
    required this.longitude,
    required this.address,
    this.city = '',
    this.country = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'city': city,
      'country': country,
    };
  }

  factory LocationData.fromMap(Map<String, dynamic> map) {
    return LocationData(
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      address: map['address'] as String? ?? '',
      city: map['city'] as String? ?? '',
      country: map['country'] as String? ?? '',
    );
  }
}
