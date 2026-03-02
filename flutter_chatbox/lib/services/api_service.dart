import 'package:dio/dio.dart';
import '../models/chat_config.dart';
import '../models/chat_message.dart';

class ApiService {
  final Dio _dio = Dio();

  Future<ChatMessage> sendMessage({
    required ChatConfig config,
    required List<ChatMessage> history,
    String? forcedPrompt,
  }) async {
    final messages = <Map<String, String>>[];

    // Add forced prompt if exists
    if (forcedPrompt != null) {
      messages.add({'role': 'system', 'content': forcedPrompt});
    }

    // Add history
    for (var msg in history) {
      messages.add({'role': msg.role, 'content': msg.content});
    }

    try {
      final response = await _dio.post(
        '${config.baseUrl}/chat/completions',
        data: {
          'model': config.model,
          'messages': messages,
          'stream': false,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer ${config.apiKey}',
            'Content-Type': 'application/json',
          },
        ),
      );

      final data = response.data;
      final choice = data['choices'][0]['message'];
      final usage = data['usage'];

      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        role: 'assistant',
        content: choice['content'] as String,
        timestamp: DateTime.now(),
        tokensUsed: usage?['total_tokens'] as int?,
        model: config.model,
      );
    } on DioException catch (e) {
      throw Exception('API error: ${e.message}');
    }
  }
}
