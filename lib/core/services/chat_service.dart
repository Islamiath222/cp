import 'package:flutter/foundation.dart';
import '../../models/message_model.dart';
import 'supabase_service.dart';

class ChatService extends ChangeNotifier {
  Future<String> getOrCreateChat({
    required String currentUserId,
    required String otherUserId,
    required String otherUserName,
    String? otherUserPhoto,
  }) async {
    final sorted = [currentUserId, otherUserId]..sort();
    final chatId = '${sorted[0]}_${sorted[1]}';

    final existing = await supabase
        .from('chats')
        .select('id')
        .eq('id', chatId)
        .maybeSingle();

    if (existing == null) {
      await supabase.from('chats').insert({
        'id': chatId,
        'participant_ids': [currentUserId, otherUserId],
        'participant_names': [otherUserName],
        'participant_photos': [otherUserPhoto ?? ''],
        'is_active': true,
      });
    }

    return chatId;
  }

  Stream<List<MessageModel>> getMessagesStream(String chatId) {
    return supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('chat_id', chatId)
        .order('created_at')
        .map((rows) =>
            rows.map((r) => MessageModel.fromMap(r, r['id'] as String)).toList());
  }

  Stream<List<ChatModel>> getUserChatsStream(String userId) {
    return supabase
        .from('chats')
        .stream(primaryKey: ['id'])
        .map((rows) {
          final chats = rows
              .where((r) {
                final ids = r['participant_ids'];
                return ids is List && ids.contains(userId);
              })
              .map((r) => ChatModel.fromMap(r, r['id'] as String))
              .toList();
          chats.sort((a, b) {
            if (a.lastMessageTime == null) return 1;
            if (b.lastMessageTime == null) return -1;
            return b.lastMessageTime!.compareTo(a.lastMessageTime!);
          });
          return chats;
        });
  }

  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String text,
  }) async {
    await supabase.from('messages').insert({
      'chat_id': chatId,
      'sender_id': senderId,
      'sender_name': senderName,
      'text': text,
      'is_read': false,
    });
    await supabase.from('chats').update({
      'last_message': text,
      'last_message_time': DateTime.now().toIso8601String(),
    }).eq('id', chatId);
  }

  Stream<int> getUnreadCountStream(String userId) {
    return supabase
        .from('chats')
        .stream(primaryKey: ['id'])
        .map((rows) => rows.where((r) {
              final ids = r['participant_ids'];
              return ids is List && ids.contains(userId);
            }).length);
  }
}
