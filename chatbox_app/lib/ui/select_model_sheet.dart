import 'package:flutter/material.dart';

import '../app_state.dart';

Future<String?> showSelectModelSheet({
  required BuildContext context,
  required AppState state,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _SelectModelSheet(state: state),
  );
}

class _SelectModelSheet extends StatefulWidget {
  const _SelectModelSheet({required this.state});

  final AppState state;

  @override
  State<_SelectModelSheet> createState() => _SelectModelSheetState();
}

class _SelectModelSheetState extends State<_SelectModelSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _tabs.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final height = media.size.height * 0.88;

    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: height,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 12),
              TabBar(
                controller: _tabs,
                labelColor: Colors.black,
                unselectedLabelColor: Colors.grey.shade600,
                indicatorColor: const Color(0xFF3B82F6),
                indicatorWeight: 2.5,
                tabs: const [
                  Tab(text: '全部'),
                  Tab(text: '收藏'),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                child: TextField(
                  controller: _search,
                  decoration: InputDecoration(
                    hintText: '搜索模型',
                    prefixIcon: const Icon(Icons.search, size: 18),
                    filled: true,
                    fillColor: const Color(0xFFF3F4F6),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabs,
                  children: [
                    _ModelList(
                      state: widget.state,
                      query: _search.text,
                      onlyFavorites: false,
                    ),
                    _ModelList(
                      state: widget.state,
                      query: _search.text,
                      onlyFavorites: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModelList extends StatelessWidget {
  const _ModelList({
    required this.state,
    required this.query,
    required this.onlyFavorites,
  });

  final AppState state;
  final String query;
  final bool onlyFavorites;

  @override
  Widget build(BuildContext context) {
    final q = query.trim().toLowerCase();
    final filtered = state.models.where((m) {
      if (!state.isProviderConfigured(m.providerId)) return false;
      if (onlyFavorites && !m.favorite) return false;
      if (q.isEmpty) return true;
      return m.name.toLowerCase().contains(q);
    }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            '暂无可用模型，请先在 设置 -> 模型提供方 中配置 API Host(url) 和 API Key',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
        ),
      );
    }

    final byProvider = <String, List<ModelInfo>>{};
    for (final m in filtered) {
      byProvider.putIfAbsent(m.providerId, () => <ModelInfo>[]).add(m);
    }

    final providerOrder = state.providers.map((p) => p.id).toList();
    providerOrder.addAll(byProvider.keys.where((k) => !providerOrder.contains(k)));

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        for (final providerId in providerOrder)
          if (byProvider[providerId]?.isNotEmpty ?? false)
            _ProviderGroup(
              state: state,
              providerId: providerId,
              models: byProvider[providerId]!,
            ),
      ],
    );
  }
}

class _ProviderGroup extends StatelessWidget {
  const _ProviderGroup({
    required this.state,
    required this.providerId,
    required this.models,
  });

  final AppState state;
  final String providerId;
  final List<ModelInfo> models;

  @override
  Widget build(BuildContext context) {
    final provider = state.providers.firstWhere(
      (p) => p.id == providerId,
      orElse: () => ProviderInfo(
        id: providerId,
        name: providerId,
        icon: Icons.circle,
        color: Colors.grey,
      ),
    );

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: true,
        tilePadding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
        childrenPadding: const EdgeInsets.only(bottom: 6),
        title: Row(
          children: [
            Icon(provider.icon, size: 18, color: provider.color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                provider.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              '${models.length}',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ],
        ),
        children: [
          for (final m in models) _ModelRow(state: state, model: m),
        ],
      ),
    );
  }
}

class _ModelRow extends StatelessWidget {
  const _ModelRow({required this.state, required this.model});

  final AppState state;
  final ModelInfo model;

  @override
  Widget build(BuildContext context) {
    final selected = model.id == state.selectedModelId;
    final bg = selected ? const Color(0xFFEFF6FF) : Colors.transparent;

    return InkWell(
      onTap: () => Navigator.of(context).pop(model.id),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? const Color(0xFFBFDBFE) : const Color(0xFFE5E7EB),
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.chat_bubble_outline, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      model.name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                  if (model.isPro) ...[
                    const SizedBox(width: 8),
                    _Badge(text: 'PRO'),
                  ],
                ],
              ),
            ),
            Icon(Icons.key, size: 16, color: Colors.grey.shade500),
            const SizedBox(width: 6),
            Icon(Icons.settings, size: 16, color: Colors.grey.shade500),
            const SizedBox(width: 6),
            IconButton(
              onPressed: () => state.toggleModelFavorite(model.id),
              icon: Icon(
                model.favorite ? Icons.star : Icons.star_border,
                size: 18,
                color: Colors.grey.shade600,
              ),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Color(0xFF2563EB),
        ),
      ),
    );
  }
}
