import 'package:json_annotation/json_annotation.dart';

part 'chat_config.g.dart';

@JsonSerializable()
class ChatConfig {
  final String vendor; // e.g., 'OpenAI', 'DeepSeek'
  final String apiKey;
  final String baseUrl;
  final String model;

  ChatConfig({
    required this.vendor,
    required this.apiKey,
    required this.baseUrl,
    required this.model,
  });

  factory ChatConfig.fromJson(Map<String, dynamic> json) => _$ChatConfigFromJson(json);
  Map<String, dynamic> toJson() => _$ChatConfigToJson(this);

  static ChatConfig empty() => ChatConfig(vendor: '', apiKey: '', baseUrl: '', model: '');
}
