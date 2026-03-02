import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/chat_session.dart';
import '../models/knowledge_base.dart';

class ExportService {
  Future<String> exportSessionToMarkdown(ChatSession session) async {
    final buffer = StringBuffer();
    buffer.writeln('# ${session.title}');
    buffer.writeln('Created: ${session.createdAt}');
    buffer.writeln();

    for (var msg in session.messages) {
      buffer.writeln('### ${msg.role.toUpperCase()} (${msg.timestamp})');
      buffer.writeln(msg.content);
      buffer.writeln();
    }

    return await _saveToFile('session_${session.id}.md', buffer.toString());
  }

  Future<String> exportKBToMarkdown(KnowledgeBase kb) async {
    final buffer = StringBuffer();
    buffer.writeln('# Knowledge Base: ${kb.name}');
    if (kb.description != null) buffer.writeln('Description: ${kb.description}');
    buffer.writeln();

    for (var entry in kb.entries) {
      buffer.writeln('## From Session: ${entry.sessionTitle} (Added: ${entry.addedAt})');
      buffer.writeln('### ${entry.message.role.toUpperCase()} (${entry.message.timestamp})');
      buffer.writeln(entry.message.content);
      buffer.writeln('---');
      buffer.writeln();
    }

    return await _saveToFile('kb_${kb.id}.md', buffer.toString());
  }

  Future<String> _saveToFile(String fileName, String content) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsString(content);
    return file.path;
  }
}
