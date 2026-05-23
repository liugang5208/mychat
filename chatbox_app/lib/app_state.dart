import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

enum ChatRole { user, assistant, system }

class ChatMessage {
  ChatMessage({
    required this.role,
    required this.text,
    this.metaTitle,
    this.metaSubtitle,
    this.isStreaming = false,
  });

  final ChatRole role;
  String text;
  String? metaTitle;
  String? metaSubtitle;
  bool isStreaming;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'role': role.name,
    'text': text,
    'metaTitle': metaTitle,
    'metaSubtitle': metaSubtitle,
  };

  static ChatMessage fromJson(Map<String, dynamic> json) {
    final roleName = json['role'] as String? ?? 'assistant';
    return ChatMessage(
      role: ChatRole.values.firstWhere(
        (it) => it.name == roleName,
        orElse: () => ChatRole.assistant,
      ),
      text: (json['text'] as String?) ?? '',
      metaTitle: json['metaTitle'] as String?,
      metaSubtitle: json['metaSubtitle'] as String?,
    );
  }
}

class Conversation {
  Conversation({
    required this.id,
    required this.title,
    required this.leading,
    this.starred = false,
    this.hasOverflow = false,
  });

  final String id;
  String title;
  final IconData leading;
  bool starred;
  final bool hasOverflow;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'title': title,
    'starred': starred,
    'hasOverflow': hasOverflow,
  };

  static Conversation fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '新对话',
      leading: Icons.chat_bubble_outline,
      starred: (json['starred'] as bool?) ?? false,
      hasOverflow: (json['hasOverflow'] as bool?) ?? false,
    );
  }
}

class ModelInfo {
  ModelInfo({
    required this.id,
    required this.name,
    required this.providerId,
    this.isPro = false,
    this.favorite = false,
  });

  final String id;
  final String name;
  final String providerId;
  final bool isPro;
  bool favorite;
}

class ProviderInfo {
  ProviderInfo({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.connected = false,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final bool connected;
}

class ProviderConfig {
  ProviderConfig({
    required this.providerId,
    this.apiKey = '',
    this.apiHost = '',
    List<String>? models,
  }) : models = models ?? <String>[];

  final String providerId;
  String apiKey;
  String apiHost;
  final List<String> models;
}

class AppState extends ChangeNotifier {
  static const String _storageKey = 'chatbox_app_state_v1';

  AppState({
    required List<Conversation> conversations,
    required Map<String, List<ChatMessage>> messagesByConversation,
    required List<ModelInfo> models,
    required List<ProviderInfo> providers,
    required Map<String, ProviderConfig> providerConfigs,
    required String selectedConversationId,
    required String selectedModelId,
  }) : _conversations = conversations,
       _messagesByConversation = messagesByConversation,
       _models = models,
       _providers = providers,
       _providerConfigs = providerConfigs,
       _selectedConversationId = selectedConversationId,
       _selectedModelId = selectedModelId;

  static AppState seeded() {
    final conversations = <Conversation>[
      Conversation(
        id: 'just_chat',
        title: 'Just chat',
        leading: Icons.chat_bubble_outline,
        starred: true,
      ),
      Conversation(
        id: 'markdown_101',
        title: 'Markdown 101 (Example)',
        leading: Icons.chat_bubble_outline,
        starred: true,
      ),
      Conversation(
        id: 'software_dev',
        title: 'Software Developer (Example)',
        leading: Icons.person,
        starred: true,
      ),
      Conversation(
        id: 'greeting',
        title: '问好开端',
        leading: Icons.chat_bubble_outline,
        hasOverflow: true,
      ),
      Conversation(
        id: 'translator',
        title: 'Translator (Example)',
        leading: Icons.translate,
        hasOverflow: true,
      ),
      Conversation(
        id: 'smi',
        title: 'Social Media Influencer…',
        leading: Icons.alternate_email,
        hasOverflow: true,
      ),
      Conversation(
        id: 'travel',
        title: 'Travel Guide (Example)',
        leading: Icons.flight,
        hasOverflow: true,
      ),
      Conversation(
        id: 'chartwhiz',
        title: 'ChartWhiz',
        leading: Icons.auto_graph,
        hasOverflow: true,
      ),
      Conversation(
        id: 'snake',
        title: 'Snake Game (Artifact…',
        leading: Icons.videogame_asset,
        hasOverflow: true,
      ),
    ];

    final messagesByConversation = <String, List<ChatMessage>>{
      'greeting': [
        ChatMessage(
          role: ChatRole.system,
          text: 'You are a helpful assistant.',
        ),
        ChatMessage(role: ChatRole.user, text: '你好'),
        ChatMessage(
          role: ChatRole.assistant,
          metaTitle: '已深度思考（0.0s）',
          text: '你好！有什么我可以帮助你的吗？',
          metaSubtitle: 'tokens used: 489, model: Chatbox AI (Chatbox AI 3.5)',
        ),
      ],
    };

    final providers = <ProviderInfo>[
      ProviderInfo(
        id: 'chatbox',
        name: 'Chatbox AI',
        icon: Icons.chat_bubble,
        color: const Color(0xFFF97316),
        connected: true,
      ),
      ProviderInfo(
        id: 'openai',
        name: 'OpenAI',
        icon: Icons.circle,
        color: const Color(0xFF111827),
      ),
      ProviderInfo(
        id: 'openai_responses',
        name: 'OpenAI (Responses)',
        icon: Icons.circle,
        color: const Color(0xFF111827),
      ),
      ProviderInfo(
        id: 'gemini',
        name: 'Gemini',
        icon: Icons.auto_awesome,
        color: const Color(0xFF3B82F6),
      ),
      ProviderInfo(
        id: 'claude',
        name: 'Claude',
        icon: Icons.blur_circular,
        color: const Color(0xFFF59E0B),
      ),
      ProviderInfo(
        id: 'deepseek',
        name: 'DeepSeek',
        icon: Icons.travel_explore,
        color: const Color(0xFF2563EB),
      ),
      ProviderInfo(
        id: 'openrouter',
        name: 'OpenRouter',
        icon: Icons.route,
        color: const Color(0xFF111827),
      ),
      ProviderInfo(
        id: 'ollama',
        name: 'Ollama',
        icon: Icons.cloud,
        color: const Color(0xFF9CA3AF),
      ),
      ProviderInfo(
        id: 'lmstudio',
        name: 'LM Studio',
        icon: Icons.memory,
        color: const Color(0xFF7C3AED),
      ),
      ProviderInfo(
        id: 'azure_openai',
        name: 'Azure OpenAI',
        icon: Icons.public,
        color: const Color(0xFF111827),
      ),
    ];

    final models = <ModelInfo>[
      ModelInfo(
        id: 'chatbox_ai_3_5',
        name: 'Chatbox AI 3.5',
        providerId: 'chatbox',
      ),
      ModelInfo(
        id: 'chatbox_ai_4',
        name: 'Chatbox AI 4',
        providerId: 'chatbox',
        isPro: true,
      ),
      ModelInfo(
        id: 'gemini_3_1_pro',
        name: 'Gemini 3.1 Pro',
        providerId: 'gemini',
        isPro: true,
      ),
      ModelInfo(
        id: 'gemini_3_pro',
        name: 'Gemini 3 Pro',
        providerId: 'gemini',
        isPro: true,
      ),
      ModelInfo(
        id: 'gpt_5_2',
        name: 'GPT 5.2',
        providerId: 'openai',
        isPro: true,
      ),
      ModelInfo(
        id: 'gemini_3_flash',
        name: 'Gemini 3 Flash',
        providerId: 'gemini',
      ),
      ModelInfo(
        id: 'deepseek_v3_2',
        name: 'DeepSeek V3.2',
        providerId: 'deepseek',
      ),
      ModelInfo(
        id: 'deepseek_v3_2_think',
        name: 'DeepSeek V3.2 Think',
        providerId: 'deepseek',
      ),
      ModelInfo(id: 'deepseek_r1', name: 'DeepSeek R1', providerId: 'deepseek'),
      ModelInfo(id: 'kimi_k2_5', name: 'Kimi K2.5', providerId: 'openrouter'),
      ModelInfo(
        id: 'qwen_3_5_plus',
        name: 'Qwen3.5 Plus',
        providerId: 'openrouter',
        isPro: true,
      ),
      ModelInfo(id: 'glm_5', name: 'GLM-5', providerId: 'openrouter'),
    ];

    final providerConfigs = <String, ProviderConfig>{
      'openai': ProviderConfig(
        providerId: 'openai',
        apiHost: 'https://api.openai.com',
        models: [
          'gpt-5.1',
          'gpt-5-chat-latest',
          'gpt-5',
          'gpt-5-mini',
          'gpt-5-nano',
          'gpt-4o',
        ],
      ),
    };

    final state = AppState(
      conversations: conversations,
      messagesByConversation: messagesByConversation,
      models: models,
      providers: providers,
      providerConfigs: providerConfigs,
      selectedConversationId: 'greeting',
      selectedModelId: 'chatbox_ai_3_5',
    );
    state._ensureSelectedModelValid();
    return state;
  }

  static Future<AppState> loadFromLocal() async {
    final state = AppState.seeded();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return state;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return state;

      final providerConfigsRaw = decoded['providerConfigs'];
      if (providerConfigsRaw is Map<String, dynamic>) {
        state._providerConfigs
          ..clear()
          ..addAll(_decodeProviderConfigs(providerConfigsRaw));
      }

      final conversationsRaw = decoded['conversations'];
      if (conversationsRaw is List) {
        final conversations = conversationsRaw
            .whereType<Map>()
            .map((it) => Conversation.fromJson(Map<String, dynamic>.from(it)))
            .where((it) => it.id.isNotEmpty)
            .toList();
        if (conversations.isNotEmpty) {
          state._conversations
            ..clear()
            ..addAll(conversations);
        }
      }

      final messagesRaw = decoded['messagesByConversation'];
      if (messagesRaw is Map<String, dynamic>) {
        state._messagesByConversation
          ..clear()
          ..addAll(_decodeMessagesByConversation(messagesRaw));
      }

      final selectedConversationId = decoded['selectedConversationId'];
      if (selectedConversationId is String &&
          selectedConversationId.isNotEmpty) {
        state._selectedConversationId = selectedConversationId;
      }

      final selectedModelId = decoded['selectedModelId'];
      if (selectedModelId is String && selectedModelId.isNotEmpty) {
        state._selectedModelId = selectedModelId;
      }

      final favoritesRaw = decoded['favoriteModelIds'];
      if (favoritesRaw is List) {
        state._favoriteModelIds
          ..clear()
          ..addAll(favoritesRaw.whereType<String>());
      }

      state._ensureSelectedModelValid();
      state._ensureSelectedConversationValid();
    } catch (_) {
      // Ignore malformed local data and fallback to defaults.
    }

    return state;
  }

  static Map<String, ProviderConfig> _decodeProviderConfigs(
    Map<String, dynamic> raw,
  ) {
    final result = <String, ProviderConfig>{};
    raw.forEach((providerId, cfgRaw) {
      if (cfgRaw is! Map<String, dynamic>) return;
      final modelsRaw = cfgRaw['models'];
      final models = <String>[
        if (modelsRaw is List) ...modelsRaw.whereType<String>(),
      ];
      result[providerId] = ProviderConfig(
        providerId: providerId,
        apiKey: (cfgRaw['apiKey'] as String?) ?? '',
        apiHost: (cfgRaw['apiHost'] as String?) ?? '',
        models: models,
      );
    });
    return result;
  }

  static Map<String, List<ChatMessage>> _decodeMessagesByConversation(
    Map<String, dynamic> raw,
  ) {
    final result = <String, List<ChatMessage>>{};
    raw.forEach((conversationId, messagesRaw) {
      if (messagesRaw is! List) return;
      result[conversationId] = messagesRaw
          .whereType<Map>()
          .map((it) => ChatMessage.fromJson(Map<String, dynamic>.from(it)))
          .toList();
    });
    return result;
  }

  final List<Conversation> _conversations;
  final Map<String, List<ChatMessage>> _messagesByConversation;
  final List<ModelInfo> _models;
  final List<ProviderInfo> _providers;
  final Map<String, ProviderConfig> _providerConfigs;
  final Set<String> _favoriteModelIds = <String>{};
  final Set<String> _generatingConversationIds = <String>{};
  String _selectedConversationId;
  String _selectedModelId;

  List<Conversation> get conversations => List.unmodifiable(_conversations);
  List<ProviderInfo> get providers => List.unmodifiable(_providers);
  List<ModelInfo> get models => List.unmodifiable(_buildConfiguredModels());

  String get selectedConversationId => _selectedConversationId;
  String get selectedModelId => _selectedModelId;
  bool get hasConfiguredModel => _buildConfiguredModels().isNotEmpty;

  Conversation get selectedConversation =>
      _conversations.firstWhere((c) => c.id == _selectedConversationId);

  ModelInfo get selectedModel {
    final available = _buildConfiguredModels();
    if (available.isEmpty) {
      return ModelInfo(id: '', name: '未配置模型', providerId: '');
    }
    for (final model in available) {
      if (model.id == _selectedModelId) return model;
    }
    return available.first;
  }

  List<ChatMessage> messagesFor(String conversationId) =>
      List.unmodifiable(_messagesByConversation[conversationId] ?? const []);

  bool isGeneratingFor(String conversationId) =>
      _generatingConversationIds.contains(conversationId);

  ProviderConfig configFor(String providerId) =>
      _providerConfigs.putIfAbsent(providerId, () {
        return ProviderConfig(providerId: providerId);
      });

  bool isProviderConfigured(String providerId) {
    final cfg = _providerConfigs[providerId];
    if (cfg == null) return false;
    return cfg.apiKey.trim().isNotEmpty && cfg.apiHost.trim().isNotEmpty;
  }

  List<ModelInfo> _buildConfiguredModels() {
    final list = <ModelInfo>[];
    for (final entry in _providerConfigs.entries) {
      final providerId = entry.key;
      final cfg = entry.value;
      if (!isProviderConfigured(providerId)) continue;
      for (final rawName in cfg.models) {
        final name = rawName.trim();
        if (name.isEmpty) continue;
        final id = '$providerId::$name';
        final template = _models
            .where((m) => m.providerId == providerId)
            .firstWhere(
              (m) => m.name.toLowerCase() == name.toLowerCase(),
              orElse: () =>
                  ModelInfo(id: id, name: name, providerId: providerId),
            );
        list.add(
          ModelInfo(
            id: id,
            name: name,
            providerId: providerId,
            isPro: template.isPro,
            favorite: _favoriteModelIds.contains(id),
          ),
        );
      }
    }
    return list;
  }

  void _ensureSelectedModelValid() {
    final available = _buildConfiguredModels();
    if (available.isEmpty) return;
    final exists = available.any((m) => m.id == _selectedModelId);
    if (!exists) {
      _selectedModelId = available.first.id;
    }
  }

  void _ensureSelectedConversationValid() {
    if (_conversations.isEmpty) {
      final id = _createConversationId();
      _conversations.add(
        Conversation(id: id, title: '新对话', leading: Icons.chat_bubble_outline),
      );
    }
    final exists = _conversations.any((c) => c.id == _selectedConversationId);
    if (!exists) {
      _selectedConversationId = _conversations.first.id;
    }
  }

  Future<void> _saveToLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = <String, dynamic>{
      'providerConfigs': {
        for (final entry in _providerConfigs.entries)
          entry.key: {
            'apiKey': entry.value.apiKey,
            'apiHost': entry.value.apiHost,
            'models': entry.value.models,
          },
      },
      'conversations': _conversations.map((it) => it.toJson()).toList(),
      'messagesByConversation': {
        for (final entry in _messagesByConversation.entries)
          entry.key: entry.value.map((it) => it.toJson()).toList(),
      },
      'selectedConversationId': _selectedConversationId,
      'selectedModelId': _selectedModelId,
      'favoriteModelIds': _favoriteModelIds.toList(),
    };
    await prefs.setString(_storageKey, jsonEncode(payload));
  }

  void _persist() {
    unawaited(_saveToLocal());
  }

  String _createConversationId() =>
      'conv_${DateTime.now().microsecondsSinceEpoch}';

  String createConversation({String title = '新对话'}) {
    final id = _createConversationId();
    _conversations.insert(
      0,
      Conversation(
        id: id,
        title: title.trim().isEmpty ? '新对话' : title.trim(),
        leading: Icons.chat_bubble_outline,
      ),
    );
    _messagesByConversation.putIfAbsent(id, () => <ChatMessage>[]);
    _selectedConversationId = id;
    _persist();
    notifyListeners();
    return id;
  }

  void renameConversation(String conversationId, String newTitle) {
    final title = newTitle.trim();
    if (title.isEmpty) return;
    final idx = _conversations.indexWhere((c) => c.id == conversationId);
    if (idx < 0) return;
    _conversations[idx].title = title;
    _persist();
    notifyListeners();
  }

  void selectConversation(String id) {
    if (!_conversations.any((c) => c.id == id)) return;
    _selectedConversationId = id;
    _persist();
    notifyListeners();
  }

  void toggleConversationStar(String id) {
    final c = _conversations.firstWhere((it) => it.id == id);
    c.starred = !c.starred;
    _persist();
    notifyListeners();
  }

  void selectModel(String modelId) {
    if (!_buildConfiguredModels().any((m) => m.id == modelId)) return;
    _selectedModelId = modelId;
    _persist();
    notifyListeners();
  }

  void toggleModelFavorite(String modelId) {
    if (_favoriteModelIds.contains(modelId)) {
      _favoriteModelIds.remove(modelId);
    } else {
      _favoriteModelIds.add(modelId);
    }
    _persist();
    notifyListeners();
  }

  Future<void> sendMessage({
    required String conversationId,
    required String text,
  }) async {
    final content = text.trim();
    if (content.isEmpty) return;
    if (!hasConfiguredModel) {
      throw StateError('请先在设置中配置可用模型');
    }
    if (isGeneratingFor(conversationId)) return;

    final list = _messagesByConversation.putIfAbsent(
      conversationId,
      () => <ChatMessage>[],
    );
    list.add(ChatMessage(role: ChatRole.user, text: content));
    final assistant = ChatMessage(
      role: ChatRole.assistant,
      metaTitle: '正在生成...',
      text: '',
      metaSubtitle: 'model: ${selectedModel.name}',
      isStreaming: true,
    );
    list.add(assistant);
    _generatingConversationIds.add(conversationId);
    _persist();
    notifyListeners();

    final start = DateTime.now();
    try {
      await _streamAssistantReply(conversationId: conversationId);
      final elapsedMs = DateTime.now().difference(start).inMilliseconds;
      assistant.metaTitle = '已完成（${(elapsedMs / 1000).toStringAsFixed(1)}s）';
      assistant.metaSubtitle = 'model: ${selectedModel.name}';
      assistant.isStreaming = false;
      _persist();
      notifyListeners();
    } catch (e) {
      assistant.isStreaming = false;
      assistant.metaTitle = '生成失败';
      assistant.text = assistant.text.isEmpty ? '请求失败：$e' : assistant.text;
      _persist();
      notifyListeners();
      rethrow;
    } finally {
      _generatingConversationIds.remove(conversationId);
      notifyListeners();
    }
  }

  List<Map<String, String>> _buildRequestMessages(String conversationId) {
    final list =
        _messagesByConversation[conversationId] ?? const <ChatMessage>[];
    final req = <Map<String, String>>[];
    for (final m in list) {
      if (m.role == ChatRole.system) {
        req.add(<String, String>{'role': 'system', 'content': m.text});
      } else if (m.role == ChatRole.user) {
        req.add(<String, String>{'role': 'user', 'content': m.text});
      } else {
        req.add(<String, String>{'role': 'assistant', 'content': m.text});
      }
    }
    return req;
  }

  Future<void> _streamAssistantReply({required String conversationId}) async {
    final providerId = selectedModel.providerId;
    final cfg = configFor(providerId);
    final host = cfg.apiHost.trim();
    if (host.isEmpty || cfg.apiKey.trim().isEmpty) {
      throw StateError('当前模型提供方未配置 API Host 或 API Key');
    }
    final uri = _buildChatCompletionsUri(host);
    final client = http.Client();
    try {
      final req = http.Request('POST', uri);
      req.headers['Authorization'] = 'Bearer ${cfg.apiKey.trim()}';
      req.headers['Content-Type'] = 'application/json';
      req.body = jsonEncode(<String, dynamic>{
        'model': selectedModel.name,
        'messages': _buildRequestMessages(conversationId),
        'stream': true,
      });

      final streamed = await client.send(req);
      if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
        final body = await streamed.stream.bytesToString();
        throw StateError(
          'HTTP ${streamed.statusCode} (${uri.toString()}): $body',
        );
      }

      final list = _messagesByConversation[conversationId]!;
      if (list.isEmpty || list.last.role != ChatRole.assistant) return;
      final assistant = list.last;
      final lines = streamed.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter());

      await for (final line in lines) {
        if (!line.startsWith('data:')) continue;
        final chunk = line.substring(5).trim();
        if (chunk == '[DONE]') break;
        if (chunk.isEmpty) continue;
        try {
          final data = jsonDecode(chunk) as Map<String, dynamic>;
          final choices = data['choices'];
          if (choices is List && choices.isNotEmpty) {
            final delta = (choices.first as Map<String, dynamic>)['delta'];
            if (delta is Map<String, dynamic>) {
              final content = delta['content'];
              if (content is String && content.isNotEmpty) {
                assistant.text += content;
                notifyListeners();
              }
            }
          }
        } catch (_) {
          // Ignore malformed stream chunks.
        }
      }
    } finally {
      client.close();
    }
  }

  Uri _buildChatCompletionsUri(String apiHostRaw) {
    final host = apiHostRaw.trim().replaceAll(RegExp(r'/+$'), '');
    if (host.endsWith('/chat/completions') ||
        host.endsWith('/v1/chat/completions')) {
      return Uri.parse(host);
    }
    if (host.endsWith('/v1')) {
      return Uri.parse('$host/chat/completions');
    }
    return Uri.parse('$host/v1/chat/completions');
  }

  void updateProviderApiKey(String providerId, String apiKey) {
    configFor(providerId).apiKey = apiKey;
    _ensureSelectedModelValid();
    _persist();
    notifyListeners();
  }

  void updateProviderApiHost(String providerId, String apiHost) {
    configFor(providerId).apiHost = apiHost;
    _ensureSelectedModelValid();
    _persist();
    notifyListeners();
  }

  void addProviderModel(String providerId, String modelName) {
    if (modelName.trim().isEmpty) return;
    final cfg = configFor(providerId);
    cfg.models.insert(0, modelName.trim());
    _ensureSelectedModelValid();
    _persist();
    notifyListeners();
  }

  void removeProviderModel(String providerId, String modelName) {
    final cfg = configFor(providerId);
    cfg.models.remove(modelName);
    _ensureSelectedModelValid();
    _persist();
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required super.notifier,
    required super.child,
  });

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree.');
    return scope!.notifier!;
  }
}
