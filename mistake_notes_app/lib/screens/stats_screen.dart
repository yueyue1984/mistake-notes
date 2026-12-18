import 'package:flutter/material.dart';

import '../db/database_helper.dart';

/// 学情页：错因分布 + 高频薄弱知识点（V1 数字版，图表放 V2）
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final _db = DatabaseHelper.instance;
  late Future<Map<String, int>> _causeFuture;
  late Future<Map<String, int>> _knowledgeFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _causeFuture = _db.countByCause();
      _knowledgeFuture = _db.countByKnowledge();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('学情'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            '错因分布',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          FutureBuilder<Map<String, int>>(
            future: _causeFuture,
            builder: (_, snap) => _buildBars(snap.data ?? {}),
          ),
          const SizedBox(height: 24),
          const Text(
            '高频薄弱知识点',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          FutureBuilder<Map<String, int>>(
            future: _knowledgeFuture,
            builder: (_, snap) => _buildKnowledgeList(snap.data ?? {}),
          ),
        ],
      ),
    );
  }

  /// 错因分布条形（按数量占比画色条）
  Widget _buildBars(Map<String, int> data) {
    if (data.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: Text('暂无数据', style: TextStyle(color: Colors.grey))),
      );
    }
    final max = data.values.reduce((a, b) => a > b ? a : b);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: data.entries.map((e) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  SizedBox(width: 72, child: Text(e.key)),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: e.value / max,
                      minHeight: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${e.value}题'),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  /// 高频知识点列表（错题最多的排最前）
  Widget _buildKnowledgeList(Map<String, int> data) {
    if (data.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: Text('暂无数据', style: TextStyle(color: Colors.grey))),
      );
    }
    return Card(
      child: Column(
        children: data.entries.take(8).map((e) {
          return ListTile(
            leading: const Icon(Icons.label_outline),
            title: Text(e.key),
            trailing: Chip(label: Text('${e.value} 题')),
          );
        }).toList(),
      ),
    );
  }
}
