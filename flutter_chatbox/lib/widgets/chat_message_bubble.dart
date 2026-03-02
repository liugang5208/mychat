import 'package:flutter/material.dart';
import '../models/chat_message.dart';

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.message,
    this.onAddToKB,
  });

  final ChatMessage message;
  final VoidCallback? onAddToKB;

  @override
  Widget build(BuildContext context) {
    if (message.isSystem) {
      return _SystemMessageBubble(content: message.content);
    }
    if (message.isBot) {
      return _BotMessageBubble(message: message, onAddToKB: onAddToKB);
    }
    return _UserMessageBubble(content: message.content);
  }
}

class _UserMessageBubble extends StatelessWidget {
  const _UserMessageBubble({required this.content});

  final String content;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.person, size: 32, color: Color(0xFF9E9E9E)),
          const SizedBox(width: 12),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFEEEEEE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                content,
                style: const TextStyle(color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BotMessageBubble extends StatelessWidget {
  const _BotMessageBubble({required this.message, this.onAddToKB});

  final ChatMessage message;
  final VoidCallback? onAddToKB;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.smart_toy, size: 32, color: Color(0xFF2196F3)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (message.tokensUsed != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.bolt, size: 14, color: Color(0xFFFF9800)),
                        const SizedBox(width: 4),
                        Text(
                          'Tokens used: ${message.tokensUsed}',
                          style: const TextStyle(
                            color: Color(0xFF9E9E9E),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                SelectableText(
                  message.content,
                  style: const TextStyle(fontSize: 16, color: Colors.black),
                ),
                if (message.model != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'model: ${message.model}',
                      style: const TextStyle(color: Color(0xFF9E9E9E), fontSize: 12),
                    ),
                  ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.copy, size: 16),
                      const SizedBox(width: 8),
                      const Icon(Icons.thumb_up_off_alt, size: 16),
                      const SizedBox(width: 8),
                      const Icon(Icons.thumb_down_off_alt, size: 16),
                      const SizedBox(width: 8),
                      PopupMenuButton(
                        icon: const Icon(Icons.more_horiz, size: 16),
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'kb',
                            child: Text('Add to Knowledge Base'),
                          ),
                        ],
                        onSelected: (value) {
                          if (value == 'kb' && onAddToKB != null) {
                            onAddToKB!();
                          }
                        },
                      ),
                    ],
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

class _SystemMessageBubble extends StatelessWidget {
  const _SystemMessageBubble({required this.content});

  final String content;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info, size: 32, color: Color(0xFFFF9800)),
          const SizedBox(width: 12),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFEEEEEE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                content,
                style: const TextStyle(color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
