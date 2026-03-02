import 'package:json_annotation/json_annotation.dart';
import 'chat_message.dart';

part 'chat_session.g.dart';

@JsonSerializable()
class ChatSession {
  final String id;
  String title;
  final DateTime createdAt;
  DateTime lastUpdatedAt;
  List<ChatMessage> messages;
  bool isStarred;

  ChatSession({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.lastUpdatedAt,
    required this.messages,
    this.isStarred = false,
  });

  factory ChatSession.fromJson(Map<String, dynamic> json) => _$ChatSessionFromJson(json);
  Map<String, dynamic> toJson() => _$ChatSessionToJson(this);

  ChatSession copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    DateTime? lastUpdatedAt,
    List<ChatMessage>? messages,
    bool? isStarred,
  }) {
    return ChatSession(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
      messages: messages ?? this.messages,
      isStarred: isStarred ?? this.isStarred,
    );
  }
}
