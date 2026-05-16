class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final String? photoUrl;
  final String? bio;
  final LocationData? location;
  final DateTime createdAt;
  final bool isVerified;
  final bool isActive;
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
      'id': uid,
      'name': name,
      'email': email,
      'phone': phone ?? '',
      'role': role,
      'photo_url': photoUrl ?? '',
      'bio': bio ?? '',
      'location_name': location?.address ?? '',
      'craft_type': craftType,
      'specialization': specialization,
      'hourly_rate': hourlyRate,
      'skills': skills,
      'rating_average': rating ?? 0.0,
      'rating_count': reviewCount ?? 0,
      'completed_jobs': completedJobs ?? 0,
      'is_available': isAvailable ?? true,
      'is_verified': isVerified,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    final photoUrl = map['photo_url'] as String? ??
        map['photoUrl'] as String? ??
        map['profileImageUrl'] as String?;
    final craftType = map['craft_type'] as String? ??
        map['craftType'] as String? ??
        map['craft'] as String?;
    final completedJobs =
        ((map['completed_jobs'] ?? map['completedJobs'] ?? map['jobsCompleted'] ?? 0) as num)
            .toInt();

    final locationName = map['location_name'] as String? ??
        map['locationName'] as String? ?? '';
    final location = locationName.isNotEmpty
        ? LocationData(
            latitude: 0,
            longitude: 0,
            address: locationName,
          )
        : null;

    return UserModel(
      uid: map['id'] as String? ?? map['uid'] as String? ?? '',
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String?,
      role: map['role'] as String? ?? 'customer',
      photoUrl: (photoUrl?.isNotEmpty == true) ? photoUrl : null,
      bio: map['bio'] as String?,
      location: location,
      createdAt: map['created_at'] is String
          ? DateTime.tryParse(map['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      isVerified: map['is_verified'] as bool? ?? map['isVerified'] as bool? ?? false,
      isActive: map['is_active'] as bool? ?? map['isActive'] as bool? ?? true,
      craftType: craftType,
      specialization: map['specialization'] as String?,
      hourlyRate: (map['hourly_rate'] ?? map['hourlyRate'] as num?)?.toDouble(),
      skills: map['skills'] != null ? List<String>.from(map['skills'] as List) : null,
      rating: (map['rating_average'] ?? map['ratingAverage'] ?? map['rating'] as num?)
          ?.toDouble(),
      reviewCount: (map['rating_count'] ?? map['ratingCount'] ?? map['reviewCount'] as num?)
          ?.toInt(),
      completedJobs: completedJobs,
      isAvailable: map['is_available'] as bool? ?? map['isAvailable'] as bool?,
    );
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

  Map<String, dynamic> toMap() => {
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
        'city': city,
        'country': country,
      };

  factory LocationData.fromMap(Map<String, dynamic> map) => LocationData(
        latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
        address: map['address'] as String? ?? '',
        city: map['city'] as String? ?? '',
        country: map['country'] as String? ?? '',
      );
}
