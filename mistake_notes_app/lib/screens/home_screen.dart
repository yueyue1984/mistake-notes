import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/mistake.dart';
import 'add_mistake_screen.dart';
import 'mistake_detail_screen.dart';

/// 首页：录入入口 + 最近错题列表
/// Stateful 是因为每次从录入页返回时都要刷新列表。
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _db = DatabaseHelper.instance;
  Future<List<Mistake>>? _mistakesFuture;
  Future<int>? _countFuture;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  /// 重新读取数据（新增/删除错题后调用）
  void _refresh() {
    setState(() {
      _mistakesFuture = _db.queryAll();
      _countFuture = _db.countAll();
    });
  }

  /// 点击「录入错题」→ 跳到录入页，返回后刷新
  Future<void> _goToAdd() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddMistakeScreen()),
    );
    _refresh();
  }

  /// 点击某条错题 → 跳到详情页，返回后刷新（可能删除了）
  Future<void> _goToDetail(Mistake mistake) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MistakeDetailScreen(mistake: mistake),
      ),
    );
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('小错题本'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _goToAdd,
        icon: const Icon(Icons.add_a_photo),
        label: const Text('录入错题'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSummaryCard(),
            const SizedBox(height: 16),
            const Text(
              '最近错题',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildList(),
            const SizedBox(height: 80), // 给悬浮按钮留空间
          ],
        ),
      ),
    );
  }

  /// 顶部「累计订正」数字卡片
  Widget _buildSummaryCard() {
    return FutureBuilder<int>(
      future: _countFuture,
      builder: (context, snapshot) {
        final count = snapshot.data ?? 0;
        return Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Icon(Icons.menu_book, size: 44),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('累计订正', style: TextStyle(fontSize: 14)),
                    Text(
                      '$count 题',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 错题列表
  Widget _buildList() {
    return FutureBuilder<List<Mistake>>(
      future: _mistakesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = snapshot.data ?? [];
        if (list.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: Text(
                '还没有错题，点右下角「录入错题」开始吧',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }
        return Column(
          children: list.map((m) => _buildItem(m)).toList(),
        );
      },
    );
  }

  /// 单条错题卡片：学科 + 知识点 + 错因 + 题目/照片预览
  Widget _buildItem(Mistake m) {
    return Card(
      child: ListTile(
        onTap: () => _goToDetail(m),
        title: Text(
          '${m.subject} · ${m.knowledge}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          m.question.isNotEmpty ? m.question : '（照片错题）',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Chip(
          label: Text(m.cause),
          labelStyle: const TextStyle(fontSize: 11),
        ),
      ),
    );
  }
}
