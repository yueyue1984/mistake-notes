import 'package:flutter/material.dart';

import '../data/question_bank.dart';
import '../models/practice_question.dart';

/// 举一反三练习页：从题库抽同类题，逐题作答、提交、看解析
class PracticeScreen extends StatefulWidget {
  final String subject;
  final String knowledge;
  const PracticeScreen({
    super.key,
    required this.subject,
    required this.knowledge,
  });

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  late final List<PracticeQuestion> _questions;
  int _index = 0;          // 当前第几题
  int? _selected;          // 当前选中的选项下标
  bool _submitted = false; // 是否已提交（提交后显示对错+解析）
  int _correctCount = 0;   // 答对题数

  @override
  void initState() {
    super.initState();
    _questions = getQuestions(widget.subject, widget.knowledge);
  }

  /// 提交当前题
  void _submit() {
    if (_selected == null) return;
    setState(() {
      _submitted = true;
      if (_selected == _questions[_index].correctIndex) _correctCount++;
    });
  }

  /// 下一题 / 完成
  void _next() {
    if (_index + 1 >= _questions.length) {
      _showResult();
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _submitted = false;
    });
  }

  /// 练习完成弹窗
  void _showResult() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('练习完成！'),
        content: Text('答对 $_correctCount / ${_questions.length} 题'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(), // 回详情页
            child: const Text('返回'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('举一反三')),
        body: const Center(
          child: Text('这个知识点还没有配套练习题，可以过会儿再试'),
        ),
      );
    }

    final q = _questions[_index];
    return Scaffold(
      appBar: AppBar(
        title: Text('举一反三 ${_index + 1}/${_questions.length}'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${widget.subject} · ${widget.knowledge}',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 12),
          Text(q.question,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          ...List.generate(q.options.length, (i) => _optionTile(q, i)),
          const SizedBox(height: 24),
          if (!_submitted)
            FilledButton(
              onPressed: _selected == null ? null : _submit,
              child: const Text('提交答案'),
            )
          else
            _buildExplanation(q),
        ],
      ),
    );
  }

  /// 单个选项：提交前可选，提交后标出对错颜色
  Widget _optionTile(PracticeQuestion q, int i) {
    Color? tileColor;
    if (_submitted) {
      if (i == q.correctIndex) {
        tileColor = Colors.green.shade100;
      } else if (i == _selected) {
        tileColor = Colors.red.shade100;
      }
    }
    return Card(
      color: tileColor,
      child: ListTile(
        title: Text('${String.fromCharCode(65 + i)}. ${q.options[i]}'),
        onTap: _submitted
            ? null
            : () => setState(() => _selected = i),
        leading: Radio<int>(
          value: i,
          groupValue: _selected,
          onChanged: _submitted
              ? null
              : (v) => setState(() => _selected = v),
        ),
      ),
    );
  }

  /// 提交后显示的解析 + 下一题按钮
  Widget _buildExplanation(PracticeQuestion q) {
    final isRight = _selected == q.correctIndex;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isRight ? Colors.green.shade50 : Colors.red.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            isRight ? '答对了！' : '再看看解析～',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isRight ? Colors.green.shade800 : Colors.red.shade800,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text('解析：${q.explanation}', style: const TextStyle(fontSize: 15)),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _next,
          icon: const Icon(Icons.arrow_forward),
          label: Text(
            _index + 1 >= _questions.length ? '完成练习' : '下一题',
          ),
        ),
      ],
    );
  }
}
