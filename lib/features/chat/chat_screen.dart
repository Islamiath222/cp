import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/providers.dart';
import '../../core/widgets/shared_widgets.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;
  final String otherName;
  final String otherUid;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.otherName,
    required this.otherUid,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _sending = false;

  final List<_LocalMsg> _localMessages = [
    _LocalMsg(
        text: 'Hello! I saw your request for electrical work. What exactly needs fixing?',
        isMine: false,
        time: '2:12 PM'),
    _LocalMsg(
        text: 'Hi! My living room sockets are dead and the breaker keeps tripping.',
        isMine: true,
        time: '2:14 PM'),
    _LocalMsg(
        text: 'I can visit tomorrow morning. I charge GH₵ 80/hr. Does that work?',
        isMine: false,
        time: '2:16 PM'),
    _LocalMsg(text: 'Works — 9am?', isMine: true, time: '2:17 PM'),
    _LocalMsg(
        text: 'Perfect. Please ensure the main switch panel is accessible.',
        isMine: false,
        time: '2:18 PM'),
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _sending = true;
      final now = TimeOfDay.now();
      _localMessages.add(_LocalMsg(
        text: text,
        isMine: true,
        time: '${now.hourOfPeriod}:${now.minute.toString().padLeft(2, '0')} ${now.period.name.toUpperCase()}',
      ));
    });
    _ctrl.clear();

    try {
      final uid = ref.read(appUserProvider)?.uid ?? 'current_user';
      await ref.read(firestoreServiceProvider).sendMessage(
            chatId: widget.chatId,
            senderId: uid,
            text: text,
          );
    } catch (_) {}

    setState(() => _sending = false);
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _call() async {
    final uri = Uri.parse('tel:+233000000000');
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: Column(
        children: [
          // Top bar
          Container(
            color: AppColors.surface1,
            padding: EdgeInsets.fromLTRB(
                16, MediaQuery.of(context).padding.top + 12, 16, 12),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => context.pop(),
                  child: const Icon(Icons.arrow_back,
                      color: AppColors.textSecondary, size: 20),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.pinkSoft,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: const Icon(Icons.person,
                      color: AppColors.pink, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.otherName,
                          style: GoogleFonts.dmSans(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w500)),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                                color: AppColors.green,
                                shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 4),
                          Text('Online',
                              style: GoogleFonts.dmSans(
                                  color: AppColors.green, fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                ),
                AppIconButton(icon: Icons.phone_outlined, onTap: _call),
                const SizedBox(width: 8),
                AppIconButton(icon: Icons.more_vert),
              ],
            ),
          ),

          // Messages
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(14),
              itemCount: _localMessages.length,
              itemBuilder: (_, i) {
                final m = _localMessages[i];
                return _MessageBubble(
                    text: m.text, isMine: m.isMine, time: m.time);
              },
            ),
          ),

          // Input bar
          Container(
            color: AppColors.surface1,
            padding: EdgeInsets.fromLTRB(
                12, 10, 12, MediaQuery.of(context).padding.bottom + 10),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.surface2,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border, width: 0.5),
                  ),
                  child: const Icon(Icons.attach_file,
                      color: AppColors.textSecondary, size: 16),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    style: GoogleFonts.dmSans(
                        color: AppColors.textPrimary, fontSize: 13),
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: 'Message ${widget.otherName}...',
                      hintStyle: GoogleFonts.dmSans(
                          color: AppColors.textTertiary, fontSize: 13),
                      filled: true,
                      fillColor: AppColors.surface2,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppRadius.full),
                          borderSide: const BorderSide(
                              color: AppColors.border, width: 0.5)),
                      enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppRadius.full),
                          borderSide: const BorderSide(
                              color: AppColors.border, width: 0.5)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppRadius.full),
                          borderSide: const BorderSide(
                              color: AppColors.pink, width: 1)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _send,
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                        color: AppColors.pink, shape: BoxShape.circle),
                    child: const Icon(Icons.send, color: Colors.white, size: 16),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final String text;
  final bool isMine;
  final String time;

  const _MessageBubble(
      {required this.text, required this.isMine, required this.time});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          mainAxisAlignment:
              isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (isMine) const Spacer(flex: 2),
            Column(
              crossAxisAlignment:
                  isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.72),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isMine ? AppColors.pink : AppColors.surface2,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: isMine
                          ? const Radius.circular(16)
                          : const Radius.circular(4),
                      bottomRight: isMine
                          ? const Radius.circular(4)
                          : const Radius.circular(16),
                    ),
                  ),
                  child: Text(text,
                      style: GoogleFonts.dmSans(
                          color: isMine ? Colors.white : AppColors.textPrimary,
                          fontSize: 13,
                          height: 1.45)),
                ),
                const SizedBox(height: 3),
                Text(time,
                    style: GoogleFonts.dmSans(
                        color: AppColors.textTertiary, fontSize: 10)),
              ],
            ),
            if (!isMine) const Spacer(flex: 2),
          ],
        ),
      );
}

class _LocalMsg {
  final String text;
  final bool isMine;
  final String time;
  _LocalMsg({required this.text, required this.isMine, required this.time});
}