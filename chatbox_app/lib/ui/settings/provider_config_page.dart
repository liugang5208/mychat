import 'package:flutter/material.dart';

import '../../app_state.dart';

class ProviderConfigPage extends StatefulWidget {
  const ProviderConfigPage({super.key, required this.providerId});

  static const routeName = '/settings/provider-config';

  final String providerId;

  @override
  State<ProviderConfigPage> createState() => _ProviderConfigPageState();
}

class _ProviderConfigPageState extends State<ProviderConfigPage> {
  bool _obscure = true;
  final TextEditingController _newModel = TextEditingController();
  late final TextEditingController _apiKey;
  late final TextEditingController _apiHost;
  bool _inited = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_inited) return;
    final cfg = AppStateScope.of(context).configFor(widget.providerId);
    _apiKey = TextEditingController(text: cfg.apiKey);
    _apiHost = TextEditingController(text: cfg.apiHost);
    _inited = true;
  }

  @override
  void dispose() {
    _newModel.dispose();
    if (_inited) {
      _apiKey.dispose();
      _apiHost.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final provider = state.providers.firstWhere(
      (p) => p.id == widget.providerId,
      orElse: () => ProviderInfo(
        id: widget.providerId,
        name: widget.providerId,
        icon: Icons.circle,
        color: Colors.grey,
      ),
    );
    final cfg = state.configFor(widget.providerId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('设置', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
        children: [
          Row(
            children: [
              Text(
                provider.name,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.open_in_new, size: 20),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          Text(
            '轻松 API 调用方式，更好的兼容性，适用于大多数 GPT 模型',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
          const SizedBox(height: 18),
          const Text('API 密钥', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  obscureText: _obscure,
                  onChanged: (v) => state.updateProviderApiKey(
                    widget.providerId,
                    v,
                  ),
                  controller: _apiKey,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    isDense: true,
                    hintText: '',
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure ? Icons.visibility_off : Icons.visibility,
                        size: 18,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 44,
                child: OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('检查完成（模拟）')),
                    );
                  },
                  child: const Text('检查'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text('API 主机', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            onChanged: (v) => state.updateProviderApiHost(widget.providerId, v),
            controller: _apiHost,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              hintText: 'https://api.openai.com',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'https://api.openai.com/v1/chat/completions',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Text('模型', style: TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              TextButton.icon(
                onPressed: () async {
                  final name = await _promptNewModel(context);
                  if (name == null) return;
                  state.addProviderModel(widget.providerId, name);
                },
                icon: const Icon(Icons.add, size: 16),
                label: const Text('新建'),
              ),
              TextButton(
                onPressed: () {},
                child: const Text('重置'),
              ),
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('获取'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                for (final model in cfg.models) ...[
                  _ModelConfigRow(
                    name: model,
                    onRemove: () => state.removeProviderModel(
                      widget.providerId,
                      model,
                    ),
                  ),
                  if (model != cfg.models.last)
                    const Divider(height: 1, indent: 12, endIndent: 12),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<String?> _promptNewModel(BuildContext context) async {
    _newModel.clear();
    return showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('新建模型'),
          content: TextField(
            controller: _newModel,
            decoration: const InputDecoration(
              hintText: '例如：gpt-4o',
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_newModel.text),
              child: const Text('添加'),
            ),
          ],
        );
      },
    );
  }
}

class _ModelConfigRow extends StatelessWidget {
  const _ModelConfigRow({required this.name, required this.onRemove});

  final String name;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.chat_bubble_outline,
                        size: 14, color: Colors.grey.shade600),
                    const SizedBox(width: 6),
                    Text(
                      '400K',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(Icons.text_snippet_outlined,
                        size: 14, color: Colors.grey.shade600),
                    const SizedBox(width: 6),
                    Text(
                      '128K',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.settings, size: 18),
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
