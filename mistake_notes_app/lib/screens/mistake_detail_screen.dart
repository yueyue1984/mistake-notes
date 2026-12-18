import 'dart:io';

import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/mistake.dart';
import 'practice_screen.dart';

/// 错题详情页：看题目/照片 + 对比答案 + 举一反三入口 + 删除
class MistakeDetailScreen extends StatelessWidget {
  final Mistake mistake;
  const MistakeDetailScreen({super.key, required this.mistake});

  /// 删除后返回上一页
  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('确认删除？'),
        content: const Text('删除后无法恢复'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed == true && mistake.id != null) {
      await DatabaseHelper.instance.delete(mistake.id!);
      if (context.mounted) Navigator.of(context).pop();
    }
  }

  /// 去举一反三练习页
  void _goToPractice(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PracticeScreen(
          subject: mistake.subject,
          knowledge: mistake.knowledge,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${mistake.subject} · ${mistake.knowledge}'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _delete(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 照片
          if (mistake.imagePath != null &&
              File(mistake.imagePath!).existsSync())
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(File(mistake.imagePath!)),
            ),
          if (mistake.imagePath != null) const SizedBox(height: 16),

          // 错因高亮条
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '错因：${mistake.cause}',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onErrorContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 题目文字
          if (mistake.question.isNotEmpty)
            _section('题目', mistake.question),

          // 答案对比
          Row(
            children: [
              Expanded(
                child: _answerBox('我的答案', mistake.myAnswer, false),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _answerBox('正确答案', mistake.correctAnswer, true),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 举一反三按钮
          FilledButton.icon(
            onPressed: () => _goToPractice(context),
            icon: const Icon(Icons.repeat),
            label: const Text('举一反三 · 练同类题'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontSize: 14, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(content, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  Widget _answerBox(String label, String answer, bool isCorrect) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCorrect
            ? Colors.green.shade50
            : Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(
            answer.isEmpty ? '—' : answer,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isCorrect ? Colors.green.shade800 : Colors.red.shade800,
            ),
          ),
        ],
      ),
    );
  }
}
