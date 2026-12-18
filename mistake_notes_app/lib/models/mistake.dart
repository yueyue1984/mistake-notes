/// 错题数据模型
/// 对应数据库里的一条错题记录，负责「对象 ↔ 数据库行」的转换。
class Mistake {
  final int? id;            // 数据库主键，新增时为空
  final String subject;     // 学科：语文 / 数学 / 英语
  final String knowledge;   // 知识点，如「两位数加减法」
  final String cause;       // 错因，取值见 cause_types.dart
  final String? imagePath;  // 错题照片在本机的存储路径（可空）
  final String question;    // 题目文字（可空时展示照片）
  final String myAnswer;    // 孩子当时写的答案
  final String correctAnswer; // 正确答案
  final String createdAt;   // 录入时间（ISO 字符串）

  const Mistake({
    this.id,
    required this.subject,
    required this.knowledge,
    required this.cause,
    this.imagePath,
    required this.question,
    required this.myAnswer,
    required this.correctAnswer,
    required this.createdAt,
  });

  /// 从数据库读取的一行(Map)转成对象
  factory Mistake.fromMap(Map<String, dynamic> map) {
    return Mistake(
      id: map['id'] as int?,
      subject: map['subject'] as String,
      knowledge: map['knowledge'] as String,
      cause: map['cause'] as String,
      imagePath: map['image_path'] as String?,
      question: map['question'] as String? ?? '',
      myAnswer: map['my_answer'] as String? ?? '',
      correctAnswer: map['correct_answer'] as String? ?? '',
      createdAt: map['created_at'] as String,
    );
  }

  /// 对象转成数据库可写入的一行(Map)；id 为空时不写入，让数据库自增
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'subject': subject,
      'knowledge': knowledge,
      'cause': cause,
      'image_path': imagePath,
      'question': question,
      'my_answer': myAnswer,
      'correct_answer': correctAnswer,
      'created_at': createdAt,
    };
  }
}
