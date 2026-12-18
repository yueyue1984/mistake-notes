import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../data/cause_types.dart';
import '../db/database_helper.dart';
import '../models/mistake.dart';

/// 录入页：拍照存图 + 手动补文字 + 选错因/知识点
class AddMistakeScreen extends StatefulWidget {
  const AddMistakeScreen({super.key});

  @override
  State<AddMistakeScreen> createState() => _AddMistakeScreenState();
}

class _AddMistakeScreenState extends State<AddMistakeScreen> {
  final _db = DatabaseHelper.instance;
  final _picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();

  String _subject = subjects.first;
  final _knowledgeController = TextEditingController();
  String _cause = causeTypes.first;
  final _questionController = TextEditingController();
  final _myAnswerController = TextEditingController();
  final _correctController = TextEditingController();

  File? _image;            // 拍到的照片
  String? _savedImagePath; // 复制到 App 私有目录后的永久路径
  bool _saving = false;

  @override
  void dispose() {
    _knowledgeController.dispose();
    _questionController.dispose();
    _myAnswerController.dispose();
    _correctController.dispose();
    super.dispose();
  }

  /// 拍照 或 从相册选图，然后永久保存到 App 自己的目录
  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 80);
    if (picked == null) return;

    // 照片先存在临时目录，App 重启后可能丢失 → 复制到私有目录永久保存
    final dir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory('${dir.path}/mistake_images');
    if (!imagesDir.existsSync()) imagesDir.createSync(recursive: true);

    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final permanent = File('${imagesDir.path}/$fileName');
    await File(picked.path).copy(permanent.path);

    setState(() {
      _image = permanent;
      _savedImagePath = permanent.path;
    });
  }

  /// 弹出选图方式（相机 / 相册）
  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('拍照'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('从相册选'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 保存错题到数据库
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final mistake = Mistake(
        subject: _subject,
        knowledge: _knowledgeController.text.trim(),
        cause: _cause,
        imagePath: _savedImagePath,
        question: _questionController.text.trim(),
        myAnswer: _myAnswerController.text.trim(),
        correctAnswer: _correctController.text.trim(),
        createdAt: DateTime.now().toIso8601String(),
      );
      await _db.insert(mistake);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('已保存')),
        );
        Navigator.of(context).pop(true); // 返回首页并触发刷新
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败：$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('录入错题')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildPhotoPicker(),
            const SizedBox(height: 16),
            _buildSubjectRow(),
            const SizedBox(height: 12),
            TextFormField(
              controller: _knowledgeController,
              decoration: const InputDecoration(
                labelText: '知识点（如：两位数加减法）',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? '请填知识点' : null,
            ),
            const SizedBox(height: 12),
            _buildCauseRow(),
            const SizedBox(height: 12),
            TextFormField(
              controller: _questionController,
              decoration: const InputDecoration(
                labelText: '题目文字（选填，拍了照片可不填）',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _myAnswerController,
                    decoration: const InputDecoration(
                      labelText: '我的答案',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _correctController,
                    decoration: const InputDecoration(
                      labelText: '正确答案',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _saving
                ? const Center(child: CircularProgressIndicator())
                : FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save),
                    label: const Text('保存错题'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  /// 照片预览 / 点击选图
  Widget _buildPhotoPicker() {
    return GestureDetector(
      onTap: _showImageOptions,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(12),
        ),
        child: _image != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(_image!, fit: BoxFit.cover),
              )
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate, size: 48, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('点击拍照或从相册选题目', style: TextStyle(color: Colors.grey)),
                ],
              ),
      ),
    );
  }

  /// 学科下拉选择
  Widget _buildSubjectRow() {
    return Row(
      children: [
        const Text('学科：', style: TextStyle(fontSize: 16)),
        const SizedBox(width: 8),
        DropdownButton<String>(
          value: _subject,
          items: subjects
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: (v) => setState(() => _subject = v!),
        ),
      ],
    );
  }

  /// 错因下拉选择
  Widget _buildCauseRow() {
    return Row(
      children: [
        const Text('错因：', style: TextStyle(fontSize: 16)),
        const SizedBox(width: 8),
        DropdownButton<String>(
          value: _cause,
          items: causeTypes
              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              .toList(),
          onChanged: (v) => setState(() => _cause = v!),
        ),
      ],
    );
  }
}
