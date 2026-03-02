import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/knowledge_base.dart';
import '../models/chat_message.dart';
import '../services/database_service.dart';

class KnowledgeBaseProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService.instance;
  final Uuid _uuid = const Uuid();

  List<KnowledgeBase> _knowledgeBases = [];
  KnowledgeBase? _currentKB;

  List<KnowledgeBase> get knowledgeBases => _knowledgeBases;
  KnowledgeBase? get currentKB => _currentKB;

  KnowledgeBaseProvider() {
    _loadKnowledgeBases();
  }

  Future<void> _loadKnowledgeBases() async {
    _knowledgeBases = await _dbService.getKnowledgeBases();
    notifyListeners();
  }

  Future<void> createKnowledgeBase(String name, {String? description}) async {
    final kb = KnowledgeBase(
      id: _uuid.v4(),
      name: name,
      description: description,
      createdAt: DateTime.now(),
      entries: [],
    );
    _knowledgeBases.add(kb);
    await _dbService.insertKnowledgeBase(kb);
    notifyListeners();
  }

  Future<void> deleteKnowledgeBase(String id) async {
    _knowledgeBases.removeWhere((kb) => kb.id == id);
    await _dbService.deleteKnowledgeBase(id);
    notifyListeners();
  }

  Future<void> addToKnowledgeBase(String kbId, String sessionId, String sessionTitle, ChatMessage message) async {
    final entry = KnowledgeBaseEntry(
      sessionId: sessionId,
      sessionTitle: sessionTitle,
      message: message,
      addedAt: DateTime.now(),
    );
    final kbIndex = _knowledgeBases.indexWhere((kb) => kb.id == kbId);
    if (kbIndex != -1) {
      _knowledgeBases[kbIndex].entries.add(entry);
      await _dbService.insertKBEntry(kbId, entry);
      notifyListeners();
    }
  }

  Future<void> selectKB(String id) async {
    _currentKB = _knowledgeBases.firstWhere((kb) => kb.id == id);
    notifyListeners();
  }
}
