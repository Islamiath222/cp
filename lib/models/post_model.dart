import 'package:cloud_firestore/cloud_firestore.dart';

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
  

  final Timestamp createdAt;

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
    return PostModel(
      id: id,
      craftsmanId: map['craftsmanId'] ?? '',
      craftsmanName: map['craftsmanName'] ?? '',
      craftsmanImage: map['craftsmanImage'] ?? '',
      craftType: map['craftType'] ?? '',
      title: map['title'] ?? '',
      caption: map['caption'] ?? '',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      videoUrls: List<String>.from(map['videoUrls'] ?? []),
      likes: List<String>.from(map['likes'] ?? []),
      saves: List<String>.from(map['saves'] ?? []),
      latitude: (map['latitude'] ?? 0).toDouble(),
      longitude: (map['longitude'] ?? 0).toDouble(),
      address: map['address'] ?? '',
      city: map['city'] ?? '',
      createdAt: map['createdAt'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'craftsmanId': craftsmanId,
      'craftsmanName': craftsmanName,
      'craftsmanImage': craftsmanImage,
      'craftType': craftType,
      'title': title,
      'caption': caption,
      'imageUrls': imageUrls,
      'videoUrls': videoUrls,
      'likes': likes,
      'saves': saves,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'city': city,
      'createdAt': createdAt,
    };
  }
}