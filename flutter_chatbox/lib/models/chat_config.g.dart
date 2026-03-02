// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChatConfig _$ChatConfigFromJson(Map<String, dynamic> json) => ChatConfig(
  vendor: json['vendor'] as String,
  apiKey: json['apiKey'] as String,
  baseUrl: json['baseUrl'] as String,
  model: json['model'] as String,
);

Map<String, dynamic> _$ChatConfigToJson(ChatConfig instance) =>
    <String, dynamic>{
      'vendor': instance.vendor,
      'apiKey': instance.apiKey,
      'baseUrl': instance.baseUrl,
      'model': instance.model,
    };
