import 'package:flutter/material.dart';

enum ChatRole { user, assistant, system }

class ChatMessage {
  ChatMessage({
    required this.role,
    required this.text,
    this.metaTitle,
    this.metaSubtitle,
  });

  final ChatRole role;
  final String text;
  final String? metaTitle;
  final String? metaSubtitle;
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
  final String title;
  final IconData leading;
  bool starred;
  final bool hasOverflow;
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
  AppState({
    required List<Conversation> conversations,
    required Map<String, List<ChatMessage>> messagesByConversation,
    required List<ModelInfo> models,
    required List<ProviderInfo> providers,
    required Map<String, ProviderConfig> providerConfigs,
    required String selectedConversationId,
    required String selectedModelId,
  })  : _conversations = conversations,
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
        ChatMessage(
          role: ChatRole.user,
          text: '你好',
        ),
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
      ModelInfo(
        id: 'deepseek_r1',
        name: 'DeepSeek R1',
        providerId: 'deepseek',
      ),
      ModelInfo(
        id: 'kimi_k2_5',
        name: 'Kimi K2.5',
        providerId: 'openrouter',
      ),
      ModelInfo(
        id: 'qwen_3_5_plus',
        name: 'Qwen3.5 Plus',
        providerId: 'openrouter',
        isPro: true,
      ),
      ModelInfo(
        id: 'glm_5',
        name: 'GLM-5',
        providerId: 'openrouter',
      ),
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

    return AppState(
      conversations: conversations,
      messagesByConversation: messagesByConversation,
      models: models,
      providers: providers,
      providerConfigs: providerConfigs,
      selectedConversationId: 'greeting',
      selectedModelId: 'chatbox_ai_3_5',
    );
  }

  final List<Conversation> _conversations;
  final Map<String, List<ChatMessage>> _messagesByConversation;
  final List<ModelInfo> _models;
  final List<ProviderInfo> _providers;
  final Map<String, ProviderConfig> _providerConfigs;
  String _selectedConversationId;
  String _selectedModelId;

  List<Conversation> get conversations => List.unmodifiable(_conversations);
  List<ProviderInfo> get providers => List.unmodifiable(_providers);
  List<ModelInfo> get models => List.unmodifiable(_models);

  String get selectedConversationId => _selectedConversationId;
  String get selectedModelId => _selectedModelId;

  Conversation get selectedConversation =>
      _conversations.firstWhere((c) => c.id == _selectedConversationId);

  ModelInfo get selectedModel =>
      _models.firstWhere((m) => m.id == _selectedModelId);

  List<ChatMessage> messagesFor(String conversationId) =>
      List.unmodifiable(_messagesByConversation[conversationId] ?? const []);

  ProviderConfig configFor(String providerId) =>
      _providerConfigs.putIfAbsent(providerId, () {
        return ProviderConfig(providerId: providerId);
      });

  void selectConversation(String id) {
    _selectedConversationId = id;
    notifyListeners();
  }

  void toggleConversationStar(String id) {
    final c = _conversations.firstWhere((it) => it.id == id);
    c.starred = !c.starred;
    notifyListeners();
  }

  void selectModel(String modelId) {
    _selectedModelId = modelId;
    notifyListeners();
  }

  void toggleModelFavorite(String modelId) {
    final m = _models.firstWhere((it) => it.id == modelId);
    m.favorite = !m.favorite;
    notifyListeners();
  }

  void sendMessage({
    required String conversationId,
    required String text,
  }) {
    final list = _messagesByConversation.putIfAbsent(
      conversationId,
      () => <ChatMessage>[],
    );
    list.add(ChatMessage(role: ChatRole.user, text: text));
    list.add(
      ChatMessage(
        role: ChatRole.assistant,
        metaTitle: '已深度思考（0.0s）',
        text: '收到：$text',
        metaSubtitle:
            'tokens used: 57, model: Chatbox AI (${selectedModel.name})',
      ),
    );
    notifyListeners();
  }

  void updateProviderApiKey(String providerId, String apiKey) {
    configFor(providerId).apiKey = apiKey;
    notifyListeners();
  }

  void updateProviderApiHost(String providerId, String apiHost) {
    configFor(providerId).apiHost = apiHost;
    notifyListeners();
  }

  void addProviderModel(String providerId, String modelName) {
    if (modelName.trim().isEmpty) return;
    final cfg = configFor(providerId);
    cfg.models.insert(0, modelName.trim());
    notifyListeners();
  }

  void removeProviderModel(String providerId, String modelName) {
    final cfg = configFor(providerId);
    cfg.models.remove(modelName);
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
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree.');
    return scope!.notifier!;
  }
}
