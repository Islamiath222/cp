class PostModel {
  final String id;
  final String craftsmanId;
  final String craftsmanName;
  final String craftsmanImage;
  final String craftType;
  final String title;
  final String caption;
  final List<String> imageUrls;
  final List<String> videoUrls;
  final List<String> likes;
  final List<String> saves;
  final double latitude;
  final double longitude;
  final String address;
  final String city;
  final DateTime createdAt;

  PostModel({
    required this.id,
    required this.craftsmanId,
    required this.craftsmanName,
    required this.craftsmanImage,
    required this.craftType,
    required this.title,
    required this.caption,
    required this.imageUrls,
    required this.videoUrls,
    required this.likes,
    required this.saves,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.city,
    required this.createdAt,
  });

  factory PostModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parseDate(dynamic v) {
      if (v == null) return DateTime.now();
      if (v is DateTime) return v;
      if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
      return DateTime.now();
    }

    List<String> parseList(dynamic v) {
      if (v is List) return List<String>.from(v);
      return [];
    }

    return PostModel(
      id: map['id'] as String? ?? id,
      craftsmanId: map['craftsman_id'] as String? ?? map['craftsmanId'] as String? ?? '',
      craftsmanName: map['craftsman_name'] as String? ?? map['craftsmanName'] as String? ?? '',
      craftsmanImage: map['craftsman_image'] as String? ?? map['craftsmanImage'] as String? ?? '',
      craftType: map['craft_type'] as String? ?? map['craftType'] as String? ?? '',
      title: map['title'] as String? ?? '',
      caption: map['caption'] as String? ?? '',
      imageUrls: parseList(map['image_urls'] ?? map['imageUrls']),
      videoUrls: parseList(map['video_urls'] ?? map['videoUrls']),
      likes: parseList(map['likes']),
      saves: parseList(map['saves']),
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      address: map['address'] as String? ?? '',
      city: map['city'] as String? ?? '',
      createdAt: parseDate(map['created_at'] ?? map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'craftsman_id': craftsmanId,
      'craftsman_name': craftsmanName,
      'craftsman_image': craftsmanImage,
      'craft_type': craftType,
      'title': title,
      'caption': caption,
      'image_urls': imageUrls,
      'video_urls': videoUrls,
      'likes': likes,
      'saves': saves,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'city': city,
    };
  }
}
