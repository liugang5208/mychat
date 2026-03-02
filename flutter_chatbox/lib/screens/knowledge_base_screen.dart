import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/kb_provider.dart';
import '../widgets/chat_message_bubble.dart';
import '../services/export_service.dart';

class KnowledgeBaseScreen extends StatefulWidget {
  const KnowledgeBaseScreen({super.key});

  @override
  State<KnowledgeBaseScreen> createState() => _KnowledgeBaseScreenState();
}

class _KnowledgeBaseScreenState extends State<KnowledgeBaseScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final kbProvider = context.watch<KnowledgeBaseProvider>();
    final kbs = kbProvider.knowledgeBases;

    return Scaffold(
      appBar: AppBar(title: const Text('知识库模块'), backgroundColor: Colors.white, elevation: 0, iconTheme: const IconThemeData(color: Colors.black)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: '搜索所有知识库内容...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          Expanded(
            child: kbs.isEmpty
                ? const Center(child: Text('还没有知识库内容，去会话收藏吧'))
                : ListView.builder(
                    itemCount: kbs.length,
                    itemBuilder: (context, index) {
                      final kb = kbs[index];
                      final filteredEntries = kb.entries.where((e) => e.message.content.contains(_searchQuery)).toList();
                      if (_searchQuery.isNotEmpty && filteredEntries.isEmpty) return const SizedBox.shrink();
                      return ExpansionTile(
                        title: Text(kb.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${kb.entries.length} 条记录'),
                        trailing: IconButton(
                          icon: const Icon(Icons.download),
                          onPressed: () async {
                            final path = await ExportService().exportKBToMarkdown(kb);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('已导出到: $path')));
                            }
                          },
                        ),
                        children: filteredEntries.map((e) {
                          return ListTile(
                            title: Text(e.sessionTitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            subtitle: ChatMessageBubble(message: e.message),
                          );
                        }).toList(),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
