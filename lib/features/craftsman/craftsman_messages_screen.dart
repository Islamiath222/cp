import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../core/services/providers.dart';
import '../../models/message_model.dart';

class CraftsmanMessagesScreen extends ConsumerWidget {
  const CraftsmanMessagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authService = ref.read(authServiceProvider);
    final chatService = ref.read(chatServiceProvider);
    final user = authService.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Messages'),
        backgroundColor: const Color(0xFF1E3A5F),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: user == null
          ? const Center(child: Text('Please log in'))
          : StreamBuilder<List<ChatModel>>(
              stream: chatService.getUserChatsStream(user.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final chats = snapshot.data ?? [];

                if (chats.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.chat_bubble_outline_rounded,
                            size: 72, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text('No messages yet',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey)),
                        const SizedBox(height: 8),
                        const Text(
                            'When customers message you, conversations appear here',
                            style: TextStyle(color: Colors.grey),
                            textAlign: TextAlign.center),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: chats.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, indent: 72),
                  itemBuilder: (context, index) {
                    final chat = chats[index];
                    final otherName = chat.participantNames
                            .firstWhere((n) => n != (user.email ?? ''),
                                orElse: () => chat.participantNames.isNotEmpty ? chat.participantNames.first : 'Unknown');

                    final otherPhoto = chat.participantPhotos.isNotEmpty
                        ? chat.participantPhotos.first
                        : null;
                    final otherId = chat.participantIds
                        .firstWhere((id) => id != user.id, orElse: () => '');

                    return ListTile(
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        radius: 26,
                        backgroundColor:
                            const Color(0xFFFF6B35).withValues(alpha: 0.1),
                        backgroundImage: otherPhoto != null
                            ? CachedNetworkImageProvider(otherPhoto)
                            : null,
                        child: otherPhoto == null
                            ? Text(
                                otherName.isNotEmpty
                                    ? otherName[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFFF6B35)))
                            : null,
                      ),
                      title: Text(otherName,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        chat.lastMessage ?? 'Start a conversation',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      trailing: chat.lastMessageTime != null
                          ? Text(
                              DateFormat('MMM d').format(
                                  chat.lastMessageTime!),
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey))
                          : null,
                      onTap: () => context.push(
                          '/chat/${chat.id}?name=${Uri.encodeComponent(otherName)}&recipientId=$otherId'),
                    );
                  },
                );
              },
            ),
    );
  }
}
