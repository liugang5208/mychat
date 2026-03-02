import 'package:flutter/material.dart';

import '../../app_state.dart';
import 'model_providers_page.dart';

class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  static const routeName = '/settings';

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('设置', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.auto_awesome, size: 20),
            title: const Text('Chatbox AI'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF22C55E),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(Icons.chevron_right),
              ],
            ),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.grid_view, size: 20),
            title: const Text('模型提供方'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).pushNamed(
              ModelProvidersPage.routeName,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.inventory_2_outlined, size: 20),
            title: const Text('默认模型'),
            trailing: const Icon(Icons.chevron_right),
            subtitle: Text(
              state.selectedModel.name,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.language, size: 20),
            title: const Text('联网搜索'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined, size: 20),
            title: const Text('文档解析器'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.forum_outlined, size: 20),
            title: const Text('对话设置'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.tune, size: 20),
            title: const Text('常规设置'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
