import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../providers/config_provider.dart';
import '../providers/kb_provider.dart';
import '../widgets/chat_message_bubble.dart';
import '../services/export_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _forcedMode = false;
  final String _forcedPrompt = '请始终以JSON格式回复，包含 "thought" 和 "answer" 两个字段。';

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final configProvider = context.watch<ConfigProvider>();
    final currentSession = chatProvider.currentSession;

    return Scaffold(
      drawer: _HomeDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              currentSession?.title ?? 'Chatbox',
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.expand_more, color: Colors.black, size: 20),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {
              Navigator.pushNamed(context, '/search');
            },
          ),
          PopupMenuButton(
            icon: const Icon(Icons.more_horiz, color: Colors.black),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'rename', child: Text('重命名')),
              const PopupMenuItem(value: 'delete', child: Text('删除')),
              const PopupMenuItem(value: 'export', child: Text('导出为Markdown')),
            ],
            onSelected: (value) async {
              if (currentSession == null) return;
              if (value == 'rename') {
                _showRenameDialog(context, chatProvider, currentSession.id, currentSession.title);
              } else if (value == 'delete') {
                chatProvider.deleteSession(currentSession.id);
              } else if (value == 'export') {
                final path = await ExportService().exportSessionToMarkdown(currentSession);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('已导出到: $path')));
                }
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: currentSession == null
                ? const Center(child: Text('创建一个新对话开始聊天'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: currentSession.messages.length,
                    itemBuilder: (context, index) {
                      final message = currentSession.messages[index];
                      return ChatMessageBubble(
                        message: message,
                        onAddToKB: () => _showAddToKBDialog(context, currentSession.id, currentSession.title, message),
                      );
                    },
                  ),
          ),
          if (chatProvider.isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: CircularProgressIndicator(),
            ),
          _InputArea(
            controller: _controller,
            forcedMode: _forcedMode,
            onToggleForcedMode: (val) => setState(() => _forcedMode = val),
            onSend: () {
              if (_controller.text.trim().isEmpty) return;
              if (configProvider.activeConfig == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('请先在设置中配置API Key')),
                );
                return;
              }
              chatProvider.sendMessage(
                _controller.text,
                configProvider.activeConfig!,
                forcedPrompt: _forcedMode ? _forcedPrompt : null,
              );
              _controller.clear();
            },
          ),
        ],
      ),
    );
  }

  void _showRenameDialog(BuildContext context, ChatProvider provider, String id, String currentTitle) {
    final controller = TextEditingController(text: currentTitle);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('重命名会话'),
        content: TextField(controller: controller),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          TextButton(
            onPressed: () {
              provider.renameSession(id, controller.text);
              Navigator.pop(context);
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  void _showAddToKBDialog(BuildContext context, String sessionId, String sessionTitle, dynamic message) {
    final kbProvider = context.read<KnowledgeBaseProvider>();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('收藏到知识库'),
        content: kbProvider.knowledgeBases.isEmpty
            ? const Text('还没有知识库，请先在设置中创建')
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: kbProvider.knowledgeBases.map((kb) {
                  return ListTile(
                    title: Text(kb.name),
                    onTap: () {
                      kbProvider.addToKnowledgeBase(kb.id, sessionId, sessionTitle, message);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已添加到知识库')));
                    },
                  );
                }).toList(),
              ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
        ],
      ),
    );
  }
}

class _HomeDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final configProvider = context.watch<ConfigProvider>();

    return Drawer(
      width: 320,
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _DrawerHeaderRow(),
              const SizedBox(height: 24),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('对话', style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 14)),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: chatProvider.sessions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 4),
                  itemBuilder: (context, index) {
                    final session = chatProvider.sessions[index];
                    final isSelected = chatProvider.currentSession?.id == session.id;
                    return ListTile(
                      selected: isSelected,
                      selectedTileColor: const Color(0xFFE3F2FD),
                      leading: const Icon(Icons.chat_bubble_outline, size: 20),
                      title: Text(session.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                      trailing: Icon(session.isStarred ? Icons.star : Icons.circle, size: session.isStarred ? 16 : 8, color: const Color(0xFF2196F3)),
                      onTap: () {
                        chatProvider.switchSession(session.id);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              _DrawerPrimaryButton(
                label: '新对话',
                icon: Icons.add_circle_outline,
                onTap: () => chatProvider.createSession('新会话 ${chatProvider.sessions.length + 1}'),
              ),
              const SizedBox(height: 16),
              _DrawerMenuRow(
                label: '知识库管理',
                icon: Icons.library_books_outlined,
                onTap: () => Navigator.pushNamed(context, '/kb'),
              ),
              _DrawerMenuRow(
                label: '设置',
                icon: Icons.settings_outlined,
                onTap: () => Navigator.pushNamed(context, '/settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerHeaderRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Icon(Icons.chat_bubble_outline, size: 24),
        SizedBox(width: 12),
        Expanded(child: Text('Chatbox', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black))),
      ],
    );
  }
}

class _DrawerPrimaryButton extends StatelessWidget {
  const _DrawerPrimaryButton({required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(8)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: const Color(0xFF2196F3)),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Color(0xFF2196F3), fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _DrawerMenuRow extends StatelessWidget {
  const _DrawerMenuRow({required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class _InputArea extends StatelessWidget {
  const _InputArea({required this.controller, required this.onSend, required this.forcedMode, required this.onToggleForcedMode});
  final TextEditingController controller;
  final VoidCallback onSend;
  final bool forcedMode;
  final ValueChanged<bool> onToggleForcedMode;

  @override
  Widget build(BuildContext context) {
    final configProvider = context.watch<ConfigProvider>();
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(hintText: '在这里输入你的问题...', border: InputBorder.none),
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.send, color: Color(0xFF2196F3)), onPressed: onSend),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                FilterChip(
                  label: const Text('强制 JSON 格式', style: TextStyle(fontSize: 12)),
                  selected: forcedMode,
                  onSelected: onToggleForcedMode,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      const Icon(Icons.auto_awesome, size: 16),
                      const SizedBox(width: 4),
                      Text(configProvider.activeConfig?.model ?? '未配置', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
