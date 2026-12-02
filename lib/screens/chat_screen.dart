// lib/screens/chat_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/providers.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_widgets.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    _ctrl.clear();
    final role = ref.read(authProvider).valueOrNull?.role ?? 'student';
    await ref.read(chatProvider.notifier).send(role, text);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatProvider);
    final isLoading = ref.watch(chatLoadingProvider);
    final user = ref.watch(authProvider).valueOrNull;
    final cs = Theme.of(context).colorScheme;

    // Auto-scroll when messages change
    ref.listen(chatProvider, (_, __) => _scrollToBottom());

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 17,
              backgroundColor: cs.primaryContainer,
              child: Icon(Icons.smart_toy_rounded, size: 18, color: cs.primary),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('AI Assistant',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                if (user != null)
                  Text(
                    '${user.name}  ·  ${user.role[0].toUpperCase()}${user.role.substring(1)}',
                    style: TextStyle(
                      fontSize: 11,
                      color: cs.onSurface.withValues(alpha: 0.55),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              ],
            ),
          ],
        ),
        actions: [
          // New chat
          IconButton(
            tooltip: 'New chat',
            icon: const Icon(Icons.edit_note_rounded),
            onPressed: () {
              ref.read(chatProvider.notifier).clear();
              _ctrl.clear();
            },
          ),
          // Logout
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
          ),
          const SizedBox(width: 4),
        ],
      ),

      body: Column(
        children: [
          // ── Message list ─────────────────────────────────────────────────
          Expanded(
            child: messages.isEmpty && !isLoading
                ? ChatEmptyState(role: user?.role ?? 'student')
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                    itemCount: messages.length + (isLoading ? 1 : 0),
                    itemBuilder: (ctx, i) {
                      if (i == messages.length) {
                        // Typing indicator appended at bottom
                        return const Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.only(left: 2, top: 4, bottom: 4),
                            child: TypingIndicator(),
                          ),
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: MessageBubble(message: messages[i]),
                      );
                    },
                  ),
          ),

          // ── Input bar ────────────────────────────────────────────────────
          ChatInputBar(
            controller: _ctrl,
            isLoading: isLoading,
            onSend: _send,
          ),
        ],
      ),
    );
  }
}