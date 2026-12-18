/// 举一反三练习题模型
/// V1 的同类题来自 App 内置的题库（本地，不需要联网）。
class PracticeQuestion {
  final String question;        // 题干
  final List<String> options;   // 选项（4个）
  final int correctIndex;       // 正确选项下标（0开始）
  final String explanation;     // 答完后的解析

  const PracticeQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}
