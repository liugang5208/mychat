import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/chat_session.dart';
import '../models/chat_message.dart';
import '../models/knowledge_base.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('chatbox.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE sessions (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        lastUpdatedAt TEXT NOT NULL,
        isStarred INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE messages (
        id TEXT PRIMARY KEY,
        sessionId TEXT NOT NULL,
        role TEXT NOT NULL,
        content TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        tokensUsed INTEGER,
        model TEXT,
        FOREIGN KEY (sessionId) REFERENCES sessions (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE knowledge_bases (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE kb_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kbId TEXT NOT NULL,
        sessionId TEXT NOT NULL,
        sessionTitle TEXT NOT NULL,
        messageId TEXT NOT NULL,
        addedAt TEXT NOT NULL,
        FOREIGN KEY (kbId) REFERENCES knowledge_bases (id) ON DELETE CASCADE,
        FOREIGN KEY (messageId) REFERENCES messages (id) ON DELETE CASCADE
      )
    ''');
  }

  // Session operations
  Future<void> insertSession(ChatSession session) async {
    final db = await instance.database;
    await db.insert('sessions', {
      'id': session.id,
      'title': session.title,
      'createdAt': session.createdAt.toIso8601String(),
      'lastUpdatedAt': session.lastUpdatedAt.toIso8601String(),
      'isStarred': session.isStarred ? 1 : 0,
    });
    for (var message in session.messages) {
      await insertMessage(session.id, message);
    }
  }

  Future<List<ChatSession>> getSessions() async {
    final db = await instance.database;
    final maps = await db.query('sessions', orderBy: 'lastUpdatedAt DESC');
    final sessions = <ChatSession>[];
    for (var map in maps) {
      final messages = await getMessages(map['id'] as String);
      sessions.add(ChatSession(
        id: map['id'] as String,
        title: map['title'] as String,
        createdAt: DateTime.parse(map['createdAt'] as String),
        lastUpdatedAt: DateTime.parse(map['lastUpdatedAt'] as String),
        messages: messages,
        isStarred: (map['isStarred'] as int) == 1,
      ));
    }
    return sessions;
  }

  Future<void> updateSession(ChatSession session) async {
    final db = await instance.database;
    await db.update(
      'sessions',
      {
        'title': session.title,
        'lastUpdatedAt': session.lastUpdatedAt.toIso8601String(),
        'isStarred': session.isStarred ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [session.id],
    );
  }

  Future<void> deleteSession(String id) async {
    final db = await instance.database;
    await db.delete('sessions', where: 'id = ?', whereArgs: [id]);
  }

  // Message operations
  Future<void> insertMessage(String sessionId, ChatMessage message) async {
    final db = await instance.database;
    await db.insert('messages', {
      'id': message.id,
      'sessionId': sessionId,
      'role': message.role,
      'content': message.content,
      'timestamp': message.timestamp.toIso8601String(),
      'tokensUsed': message.tokensUsed,
      'model': message.model,
    });
  }

  Future<List<ChatMessage>> getMessages(String sessionId) async {
    final db = await instance.database;
    final maps = await db.query('messages', where: 'sessionId = ?', whereArgs: [sessionId], orderBy: 'timestamp ASC');
    return List.generate(maps.length, (i) {
      return ChatMessage(
        id: maps[i]['id'] as String,
        role: maps[i]['role'] as String,
        content: maps[i]['content'] as String,
        timestamp: DateTime.parse(maps[i]['timestamp'] as String),
        tokensUsed: maps[i]['tokensUsed'] as int?,
        model: maps[i]['model'] as String?,
      );
    });
  }

  // Knowledge Base operations
  Future<void> insertKnowledgeBase(KnowledgeBase kb) async {
    final db = await instance.database;
    await db.insert('knowledge_bases', {
      'id': kb.id,
      'name': kb.name,
      'description': kb.description,
      'createdAt': kb.createdAt.toIso8601String(),
    });
  }

  Future<List<KnowledgeBase>> getKnowledgeBases() async {
    final db = await instance.database;
    final maps = await db.query('knowledge_bases', orderBy: 'createdAt DESC');
    final kbs = <KnowledgeBase>[];
    for (var map in maps) {
      final entries = await getKBEntries(map['id'] as String);
      kbs.add(KnowledgeBase(
        id: map['id'] as String,
        name: map['name'] as String,
        description: map['description'] as String?,
        createdAt: DateTime.parse(map['createdAt'] as String),
        entries: entries,
      ));
    }
    return kbs;
  }

  Future<void> deleteKnowledgeBase(String id) async {
    final db = await instance.database;
    await db.delete('knowledge_bases', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> insertKBEntry(String kbId, KnowledgeBaseEntry entry) async {
    final db = await instance.database;
    await db.insert('kb_entries', {
      'kbId': kbId,
      'sessionId': entry.sessionId,
      'sessionTitle': entry.sessionTitle,
      'messageId': entry.message.id,
      'addedAt': entry.addedAt.toIso8601String(),
    });
  }

  Future<List<KnowledgeBaseEntry>> getKBEntries(String kbId) async {
    final db = await instance.database;
    final maps = await db.rawQuery('''
      SELECT e.*, m.role, m.content, m.timestamp, m.tokensUsed, m.model
      FROM kb_entries e
      JOIN messages m ON e.messageId = m.id
      WHERE e.kbId = ?
      ORDER BY e.addedAt ASC
    ''', [kbId]);

    return maps.map((map) {
      return KnowledgeBaseEntry(
        sessionId: map['sessionId'] as String,
        sessionTitle: map['sessionTitle'] as String,
        message: ChatMessage(
          id: map['messageId'] as String,
          role: map['role'] as String,
          content: map['content'] as String,
          timestamp: DateTime.parse(map['timestamp'] as String),
          tokensUsed: map['tokensUsed'] as int?,
          model: map['model'] as String?,
        ),
        addedAt: DateTime.parse(map['addedAt'] as String),
      );
    }).toList();
  }

  // Global Search
  Future<List<Map<String, dynamic>>> searchMessages(String query) async {
    final db = await instance.database;
    return await db.rawQuery('''
      SELECT m.*, s.title as sessionTitle
      FROM messages m
      JOIN sessions s ON m.sessionId = s.id
      WHERE m.content LIKE ?
      ORDER BY m.timestamp DESC
    ''', ['%$query%']);
  }
}
