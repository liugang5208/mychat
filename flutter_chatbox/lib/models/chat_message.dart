import 'package:json_annotation/json_annotation.dart';

part 'chat_message.g.dart';

@JsonSerializable()
class ChatMessage {
  final String id;
  final String role; // 'system', 'user', 'assistant'
  final String content;
  final DateTime timestamp;
  final int? tokensUsed;
  final String? model;

  ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
    this.tokensUsed,
    this.model,
  });

  bool get isBot => role == 'assistant';
  bool get isSystem => role == 'system';
  bool get isUser => role == 'user';

  factory ChatMessage.fromJson(Map<String, dynamic> json) => _$ChatMessageFromJson(json);
  Map<String, dynamic> toJson() => _$ChatMessageToJson(this);
}
