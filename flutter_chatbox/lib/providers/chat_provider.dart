import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/chat_session.dart';
import '../models/chat_message.dart';
import '../models/chat_config.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';

class ChatProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final DatabaseService _dbService = DatabaseService.instance;
  final Uuid _uuid = const Uuid();

  List<ChatSession> _sessions = [];
  ChatSession? _currentSession;
  bool _isLoading = false;

  List<ChatSession> get sessions => _sessions;
  ChatSession? get currentSession => _currentSession;
  bool get isLoading => _isLoading;

  ChatProvider() {
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    _sessions = await _dbService.getSessions();
    notifyListeners();
  }

  Future<void> createSession(String title) async {
    final session = ChatSession(
      id: _uuid.v4(),
      title: title,
      createdAt: DateTime.now(),
      lastUpdatedAt: DateTime.now(),
      messages: [],
    );
    _sessions.insert(0, session);
    _currentSession = session;
    await _dbService.insertSession(session);
    notifyListeners();
  }

  Future<void> switchSession(String id) async {
    _currentSession = _sessions.firstWhere((s) => s.id == id);
    notifyListeners();
  }

  Future<void> renameSession(String id, String newTitle) async {
    final index = _sessions.indexWhere((s) => s.id == id);
    if (index != -1) {
      _sessions[index].title = newTitle;
      _sessions[index].lastUpdatedAt = DateTime.now();
      await _dbService.updateSession(_sessions[index]);
      notifyListeners();
    }
  }

  Future<void> deleteSession(String id) async {
    _sessions.removeWhere((s) => s.id == id);
    if (_currentSession?.id == id) {
      _currentSession = _sessions.isNotEmpty ? _sessions[0] : null;
    }
    await _dbService.deleteSession(id);
    notifyListeners();
  }

  Future<void> sendMessage(String content, ChatConfig config, {String? forcedPrompt}) async {
    if (_currentSession == null) return;

    final userMessage = ChatMessage(
      id: _uuid.v4(),
      role: 'user',
      content: content,
      timestamp: DateTime.now(),
    );

    _currentSession!.messages.add(userMessage);
    _currentSession!.lastUpdatedAt = DateTime.now();
    await _dbService.insertMessage(_currentSession!.id, userMessage);
    await _dbService.updateSession(_currentSession!);
    notifyListeners();

    _isLoading = true;
    notifyListeners();

    try {
      final botMessage = await _apiService.sendMessage(
        config: config,
        history: _currentSession!.messages,
        forcedPrompt: forcedPrompt,
      );
      _currentSession!.messages.add(botMessage);
      _currentSession!.lastUpdatedAt = DateTime.now();
      await _dbService.insertMessage(_currentSession!.id, botMessage);
      await _dbService.updateSession(_currentSession!);
    } catch (e) {
      final errorMessage = ChatMessage(
        id: _uuid.v4(),
        role: 'system',
        content: 'Error: ${e.toString()}',
        timestamp: DateTime.now(),
      );
      _currentSession!.messages.add(errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<Map<String, dynamic>>> search(String query) async {
    return await _dbService.searchMessages(query);
  }
}
