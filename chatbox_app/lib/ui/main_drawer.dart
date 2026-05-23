import 'package:flutter/material.dart';

import '../app_state.dart';
import 'settings/setting_page.dart';

class MainDrawer extends StatelessWidget {
  const MainDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final conversations = state.conversations;

    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF97316),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.chat_bubble,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Chatbox',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.crop_square, size: 18),
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.search, size: 18),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 12, 8),
              child: Row(
                children: [
                  Text('对话', style: TextStyle(color: Colors.grey.shade600)),
                  const Spacer(),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.search, size: 18),
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.delete_outline, size: 18),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: conversations.length,
                itemBuilder: (context, index) {
                  final c = conversations[index];
                  final selected = c.id == state.selectedConversationId;
                  return ListTile(
                    dense: true,
                    selected: selected,
                    leading: Icon(
                      c.leading,
                      size: 18,
                      color: Colors.grey.shade700,
                    ),
                    title: Text(
                      c.title,
                      style: TextStyle(
                        fontSize: 14,
                        color: selected ? const Color(0xFF2563EB) : null,
                      ),
                    ),
                    trailing: c.starred
                        ? IconButton(
                            onPressed: () => state.toggleConversationStar(c.id),
                            icon: const Icon(
                              Icons.star,
                              color: Color(0xFF2563EB),
                            ),
                            iconSize: 18,
                            visualDensity: VisualDensity.compact,
                          )
                        : c.hasOverflow
                        ? IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.more_horiz),
                            iconSize: 18,
                            visualDensity: VisualDensity.compact,
                          )
                        : null,
                    onTap: () {
                      state.selectConversation(c.id);
                      Navigator.of(context).pop();
                    },
                  );
                },
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
              child: Column(
                children: [
                  _WideActionButton(
                    icon: Icons.add_circle_outline,
                    label: '新对话',
                    onPressed: () {
                      state.createConversation();
                      Navigator.of(context).pop();
                    },
                  ),
                  const SizedBox(height: 10),
                  _WideActionButton(
                    icon: Icons.image_outlined,
                    label: '生成图片',
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              dense: true,
              leading: const Icon(Icons.people_outline, size: 18),
              title: const Text('我的搭档', style: TextStyle(fontSize: 14)),
              onTap: () {},
            ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.settings_outlined, size: 18),
              title: const Text('设置', style: TextStyle(fontSize: 14)),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(SettingPage.routeName);
              },
            ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.help_outline, size: 18),
              title: const Text('帮助', style: TextStyle(fontSize: 14)),
              onTap: () {},
            ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.info_outline, size: 18),
              title: const Text('关于 (1.19.0)', style: TextStyle(fontSize: 14)),
              onTap: () {},
            ),
            const SafeArea(top: false, child: SizedBox(height: 6)),
          ],
        ),
      ),
    );
  }
}

class _WideActionButton extends StatelessWidget {
  const _WideActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 40,
      child: FilledButton.tonal(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFFEFF6FF),
          foregroundColor: const Color(0xFF2563EB),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
