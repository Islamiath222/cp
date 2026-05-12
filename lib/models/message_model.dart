import 'package:cloud_firestore/cloud_firestore.dart';

class ChatModel {
  final String id;
  final List<String> participantIds;
  final List<String> participantNames;
  final List<String?> participantPhotos;
  final String? lastMessage;
  final Timestamp? lastMessageTime;
  final bool isActive;

  ChatModel({
    required this.id,
    required this.participantIds,
    required this.participantNames,
    this.participantPhotos = const [],
    this.lastMessage,
    this.lastMessageTime,
    this.isActive = true,
  });

  factory ChatModel.fromMap(Map<String, dynamic> map, String id) {
    // Support both List and Map formats for participantNames
    List<String> names = [];
    if (map['participantNames'] is List) {
      names = List<String>.from(map['participantNames']);
    } else if (map['participantNames'] is Map) {
      names = (map['participantNames'] as Map).values.map((v) => v.toString()).toList();
    }

    List<String?> photos = [];
    if (map['participantPhotos'] is List) {
      photos = List<String?>.from(map['participantPhotos']);
    } else if (map['participantImages'] is Map) {
      photos = (map['participantImages'] as Map).values.map((v) => v?.toString()).toList();
    }

    return ChatModel(
      id: id,
      participantIds: List<String>.from(map['participantIds'] ?? []),
      participantNames: names,
      participantPhotos: photos,
      lastMessage: map['lastMessage'] as String?,
      lastMessageTime: map['lastMessageTime'] as Timestamp?,
      isActive: map['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
    'participantIds': participantIds,
    'participantNames': participantNames,
    'participantPhotos': participantPhotos,
    'lastMessage': lastMessage,
    'lastMessageTime': lastMessageTime,
    'isActive': isActive,
  };
}

class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String senderName;
  final String text; // message content
  final Timestamp? createdAt;
  final bool isRead;

  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderName,
    required this.text,
    this.createdAt,
    this.isRead = false,
  });

  factory MessageModel.fromMap(Map<String, dynamic> map, String id) {
    return MessageModel(
      id: id,
      chatId: map['chatId'] as String? ?? '',
      senderId: map['senderId'] as String? ?? '',
      senderName: map['senderName'] as String? ?? '',
      text: map['text'] as String? ?? map['content'] as String? ?? '',
      createdAt: map['createdAt'] as Timestamp? ?? map['timestamp'] as Timestamp?,
      isRead: map['isRead'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
    'chatId': chatId,
    'senderId': senderId,
    'senderName': senderName,
    'text': text,
    'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    'isRead': isRead,
  };
}

class TransactionModel {
  final String id;
  final String customerId;
  final String craftsmanId;
  final String customerName;
  final String craftsmanName;
  final double amount;
  final String currency;
  final String status; // 'pending', 'completed', 'disputed', 'refunded'
  final String description;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? adminNote;
  final bool adminReviewed;

  TransactionModel({
    required this.id,
    required this.customerId,
    required this.craftsmanId,
    required this.customerName,
    required this.craftsmanName,
    required this.amount,
    this.currency = 'GHS',
    required this.status,
    required this.description,
    required this.createdAt,
    this.completedAt,
    this.adminNote,
    this.adminReviewed = false,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map, String id) {
    return TransactionModel(
      id: id,
      customerId: map['customerId'] as String? ?? '',
      craftsmanId: map['craftsmanId'] as String? ?? '',
      customerName: map['customerName'] as String? ?? '',
      craftsmanName: map['craftsmanName'] as String? ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      currency: map['currency'] as String? ?? 'GHS',
      status: map['status'] as String? ?? 'pending',
      description: map['description'] as String? ?? '',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      completedAt: map['completedAt'] is Timestamp
          ? (map['completedAt'] as Timestamp).toDate()
          : null,
      adminNote: map['adminNote'] as String?,
      adminReviewed: map['adminReviewed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
    'customerId': customerId,
    'craftsmanId': craftsmanId,
    'customerName': customerName,
    'craftsmanName': craftsmanName,
    'amount': amount,
    'currency': currency,
    'status': status,
    'description': description,
    'createdAt': Timestamp.fromDate(createdAt),
    'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
    'adminNote': adminNote,
    'adminReviewed': adminReviewed,
  };
}
