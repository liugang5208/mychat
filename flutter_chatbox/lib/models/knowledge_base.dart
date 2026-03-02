import 'package:json_annotation/json_annotation.dart';
import 'chat_message.dart';

part 'knowledge_base.g.dart';

@JsonSerializable()
class KnowledgeBase {
  final String id;
  String name;
  String? description;
  DateTime createdAt;
  List<KnowledgeBaseEntry> entries;

  KnowledgeBase({
    required this.id,
    required this.name,
    this.description,
    required this.createdAt,
    required this.entries,
  });

  factory KnowledgeBase.fromJson(Map<String, dynamic> json) => _$KnowledgeBaseFromJson(json);
  Map<String, dynamic> toJson() => _$KnowledgeBaseToJson(this);
}

@JsonSerializable()
class KnowledgeBaseEntry {
  final String sessionId;
  final String sessionTitle;
  final ChatMessage message;
  final DateTime addedAt;

  KnowledgeBaseEntry({
    required this.sessionId,
    required this.sessionTitle,
    required this.message,
    required this.addedAt,
  });

  factory KnowledgeBaseEntry.fromJson(Map<String, dynamic> json) => _$KnowledgeBaseEntryFromJson(json);
  Map<String, dynamic> toJson() => _$KnowledgeBaseEntryToJson(this);
}
