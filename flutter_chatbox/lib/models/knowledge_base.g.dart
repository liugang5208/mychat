// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'knowledge_base.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

KnowledgeBase _$KnowledgeBaseFromJson(Map<String, dynamic> json) =>
    KnowledgeBase(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      entries: (json['entries'] as List<dynamic>)
          .map((e) => KnowledgeBaseEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$KnowledgeBaseToJson(KnowledgeBase instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'createdAt': instance.createdAt.toIso8601String(),
      'entries': instance.entries,
    };

KnowledgeBaseEntry _$KnowledgeBaseEntryFromJson(Map<String, dynamic> json) =>
    KnowledgeBaseEntry(
      sessionId: json['sessionId'] as String,
      sessionTitle: json['sessionTitle'] as String,
      message: ChatMessage.fromJson(json['message'] as Map<String, dynamic>),
      addedAt: DateTime.parse(json['addedAt'] as String),
    );

Map<String, dynamic> _$KnowledgeBaseEntryToJson(KnowledgeBaseEntry instance) =>
    <String, dynamic>{
      'sessionId': instance.sessionId,
      'sessionTitle': instance.sessionTitle,
      'message': instance.message,
      'addedAt': instance.addedAt.toIso8601String(),
    };
