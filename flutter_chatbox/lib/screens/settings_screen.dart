import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/config_provider.dart';
import '../providers/kb_provider.dart';
import '../models/chat_config.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final List<String> _vendors = ['OpenAI', 'DeepSeek', 'Custom'];
  String _selectedVendor = 'OpenAI';
  final TextEditingController _apiKeyController = TextEditingController();
  final TextEditingController _baseUrlController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadVendorConfig(_selectedVendor);
    });
  }

  void _loadVendorConfig(String vendor) {
    final config = context.read<ConfigProvider>().configs[vendor];
    if (config != null) {
      _apiKeyController.text = config.apiKey;
      _baseUrlController.text = config.baseUrl;
      _modelController.text = config.model;
    } else {
      _apiKeyController.clear();
      _baseUrlController.text = _getDefaultBaseUrl(vendor);
      _modelController.text = _getDefaultModel(vendor);
    }
  }

  String _getDefaultBaseUrl(String vendor) {
    if (vendor == 'OpenAI') return 'https://api.openai.com/v1';
    if (vendor == 'DeepSeek') return 'https://api.deepseek.com';
    return '';
  }

  String _getDefaultModel(String vendor) {
    if (vendor == 'OpenAI') return 'gpt-3.5-turbo';
    if (vendor == 'DeepSeek') return 'deepseek-chat';
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final configProvider = context.watch<ConfigProvider>();
    final kbProvider = context.watch<KnowledgeBaseProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('基础配置'), backgroundColor: Colors.white, elevation: 0, iconTheme: const IconThemeData(color: Colors.black)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('模型提供商', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _selectedVendor,
            items: _vendors.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
            onChanged: (val) {
              setState(() {
                _selectedVendor = val!;
                _loadVendorConfig(val);
              });
            },
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          TextField(controller: _apiKeyController, decoration: const InputDecoration(labelText: 'API Key', border: OutlineInputBorder()), obscureText: true),
          const SizedBox(height: 16),
          TextField(controller: _baseUrlController, decoration: const InputDecoration(labelText: 'Base URL', border: OutlineInputBorder())),
          const SizedBox(height: 16),
          TextField(controller: _modelController, decoration: const InputDecoration(labelText: 'Model Name', border: OutlineInputBorder())),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              final config = ChatConfig(vendor: _selectedVendor, apiKey: _apiKeyController.text, baseUrl: _baseUrlController.text, model: _modelController.text);
              configProvider.saveConfig(config);
              configProvider.setActiveVendor(_selectedVendor);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('配置已保存')));
            },
            child: const Text('保存并设置为当前使用'),
          ),
          const Divider(height: 48),
          const Text('知识库管理', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          ...kbProvider.knowledgeBases.map((kb) => ListTile(
                title: Text(kb.name),
                subtitle: Text(kb.description ?? '无描述'),
                trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => kbProvider.deleteKnowledgeBase(kb.id)),
              )),
          ElevatedButton.icon(
            onPressed: () => _showAddKBDialog(context, kbProvider),
            icon: const Icon(Icons.add),
            label: const Text('创建新知识库'),
          ),
        ],
      ),
    );
  }

  void _showAddKBDialog(BuildContext context, KnowledgeBaseProvider provider) {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('创建新知识库'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: '名称')),
            TextField(controller: descController, decoration: const InputDecoration(labelText: '描述')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          TextButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                provider.createKnowledgeBase(nameController.text, description: descController.text);
                Navigator.pop(context);
              }
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
}
