class ChatModel {
  final String id;
  final List<String> participantIds;
  final List<String> participantNames;
  final List<String?> participantPhotos;
  final String? lastMessage;
  final DateTime? lastMessageTime;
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
    DateTime? parseDate(dynamic v) {
      if (v == null) return null;
      if (v is DateTime) return v;
      if (v is String) return DateTime.tryParse(v);
      return null;
    }

    List<String> names = [];
    if (map['participant_names'] is List) {
      names = List<String>.from(map['participant_names'] as List);
    } else if (map['participantNames'] is List) {
      names = List<String>.from(map['participantNames'] as List);
    }

    List<String?> photos = [];
    if (map['participant_photos'] is List) {
      photos = List<String?>.from(map['participant_photos'] as List);
    } else if (map['participantPhotos'] is List) {
      photos = List<String?>.from(map['participantPhotos'] as List);
    }

    return ChatModel(
      id: map['id'] as String? ?? id,
      participantIds: map['participant_ids'] is List
          ? List<String>.from(map['participant_ids'] as List)
          : (map['participantIds'] is List
              ? List<String>.from(map['participantIds'] as List)
              : []),
      participantNames: names,
      participantPhotos: photos,
      lastMessage: map['last_message'] as String? ?? map['lastMessage'] as String?,
      lastMessageTime:
          parseDate(map['last_message_time'] ?? map['lastMessageTime']),
      isActive: map['is_active'] as bool? ?? map['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'participant_ids': participantIds,
        'participant_names': participantNames,
        'participant_photos': participantPhotos,
        'last_message': lastMessage,
        'last_message_time': lastMessageTime?.toIso8601String(),
        'is_active': isActive,
      };
}

class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime? createdAt;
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
    DateTime? parseDate(dynamic v) {
      if (v == null) return null;
      if (v is DateTime) return v;
      if (v is String) return DateTime.tryParse(v);
      return null;
    }

    return MessageModel(
      id: map['id'] as String? ?? id,
      chatId: map['chat_id'] as String? ?? map['chatId'] as String? ?? '',
      senderId: map['sender_id'] as String? ?? map['senderId'] as String? ?? '',
      senderName: map['sender_name'] as String? ?? map['senderName'] as String? ?? '',
      text: map['text'] as String? ?? map['content'] as String? ?? '',
      createdAt: parseDate(map['created_at'] ?? map['createdAt']),
      isRead: map['is_read'] as bool? ?? map['isRead'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'chat_id': chatId,
        'sender_id': senderId,
        'sender_name': senderName,
        'text': text,
        'is_read': isRead,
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
  final String status;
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
    DateTime parseDate(dynamic v) {
      if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
      return DateTime.now();
    }

    return TransactionModel(
      id: id,
      customerId: map['customer_id'] as String? ?? map['customerId'] as String? ?? '',
      craftsmanId: map['craftsman_id'] as String? ?? map['craftsmanId'] as String? ?? '',
      customerName: map['customer_name'] as String? ?? map['customerName'] as String? ?? '',
      craftsmanName: map['craftsman_name'] as String? ?? map['craftsmanName'] as String? ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      currency: map['currency'] as String? ?? 'GHS',
      status: map['status'] as String? ?? 'pending',
      description: map['description'] as String? ?? '',
      createdAt: parseDate(map['created_at'] ?? map['createdAt']),
      completedAt: map['completed_at'] != null
          ? DateTime.tryParse(map['completed_at'].toString())
          : null,
      adminNote: map['admin_note'] as String? ?? map['adminNote'] as String?,
      adminReviewed: map['admin_reviewed'] as bool? ?? map['adminReviewed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'customer_id': customerId,
        'craftsman_id': craftsmanId,
        'customer_name': customerName,
        'craftsman_name': craftsmanName,
        'amount': amount,
        'currency': currency,
        'status': status,
        'description': description,
        'created_at': createdAt.toIso8601String(),
        'completed_at': completedAt?.toIso8601String(),
        'admin_note': adminNote,
        'admin_reviewed': adminReviewed,
      };
}
