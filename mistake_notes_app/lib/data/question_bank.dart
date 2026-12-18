import '../models/practice_question.dart';

/// 内置精简题库（V1）
/// 结构：学科 → 知识点 → 该知识点的同类题列表。
/// 录入错题时选了「数学-两位数加减法」，练习页就从这里抽对应题。
/// 后续想扩充：直接往对应知识点里加 PracticeQuestion 即可，无需改其他代码。
final Map<String, Map<String, List<PracticeQuestion>>> questionBank = {
  '数学': {
    '两位数加减法': [
      PracticeQuestion(
        question: '计算：34 + 25 = ?',
        options: ['49', '59', '69', '58'],
        correctIndex: 1,
        explanation: '个位 4+5=9，十位 3+2=5，所以 34+25=59。',
      ),
      PracticeQuestion(
        question: '计算：72 - 18 = ?',
        options: ['54', '64', '46', '56'],
        correctIndex: 0,
        explanation: '个位 2 减 8 不够，向十位借 1 当 10，12-8=4；十位 7 借走 1 剩 6，6-1=5，所以是 54。',
      ),
      PracticeQuestion(
        question: '计算：46 + 37 = ?',
        options: ['73', '83', '84', '93'],
        correctIndex: 1,
        explanation: '个位 6+7=13，向十位进 1，写 3；十位 4+3+1=8，所以 46+37=83。',
      ),
    ],
    '表内乘法': [
      PracticeQuestion(
        question: '计算：7 × 8 = ?',
        options: ['54', '56', '63', '64'],
        correctIndex: 1,
        explanation: '乘法口诀：七八五十六，所以 7×8=56。',
      ),
      PracticeQuestion(
        question: '计算：6 × 9 = ?',
        options: ['54', '45', '56', '63'],
        correctIndex: 0,
        explanation: '乘法口诀：六九五十四，所以 6×9=54。',
      ),
      PracticeQuestion(
        question: '计算：4 × 7 = ?',
        options: ['21', '24', '28', '32'],
        correctIndex: 2,
        explanation: '乘法口诀：四七二十八，所以 4×7=28。',
      ),
    ],
  },
  '语文': {
    '多音字': [
      PracticeQuestion(
        question: '「长」在「长大」中读什么？',
        options: ['cháng', 'zhǎng', 'cháng（长短的长）', 'tǎng'],
        correctIndex: 1,
        explanation: '表示「生长、成长」时读 zhǎng，如长大、长高；表示长度时读 cháng。',
      ),
      PracticeQuestion(
        question: '「行」在「银行」中读什么？',
        options: ['xíng', 'háng', 'hàng', 'xìng'],
        correctIndex: 1,
        explanation: '「银行」里读 háng；表示走路时读 xíng，如行走。',
      ),
    ],
    '近义词': [
      PracticeQuestion(
        question: '「高兴」的近义词是下面哪个？',
        options: ['难过', '快乐', '生气', '害怕'],
        correctIndex: 1,
        explanation: '高兴和快乐都表示心情好，是近义词。',
      ),
      PracticeQuestion(
        question: '「美丽」的近义词是下面哪个？',
        options: ['漂亮', '丑陋', '高大', '干净'],
        correctIndex: 0,
        explanation: '美丽和漂亮意思相近，都形容好看。',
      ),
    ],
  },
  '英语': {
    '动物单词': [
      PracticeQuestion(
        question: '"猫" 的英文是？',
        options: ['dog', 'cat', 'bird', 'fish'],
        correctIndex: 1,
        explanation: 'cat 是猫；dog 是狗，bird 是鸟，fish 是鱼。',
      ),
      PracticeQuestion(
        question: '"大象" 的英文是？',
        options: ['elephant', 'tiger', 'monkey', 'panda'],
        correctIndex: 0,
        explanation: 'elephant 是大象；tiger 老虎，monkey 猴子，panda 熊猫。',
      ),
    ],
    '颜色单词': [
      PracticeQuestion(
        question: '"红色" 的英文是？',
        options: ['blue', 'green', 'red', 'yellow'],
        correctIndex: 2,
        explanation: 'red 是红色；blue 蓝色，green 绿色，yellow 黄色。',
      ),
      PracticeQuestion(
        question: '"蓝色" 的英文是？',
        options: ['red', 'blue', 'black', 'white'],
        correctIndex: 1,
        explanation: 'blue 是蓝色；red 红色，black 黑色，white 白色。',
      ),
    ],
  },
};

/// 按「学科 + 知识点」取同类题。
/// 如果该知识点题库里题目不足3道，就用同其他知识点补齐到最多3道，保证练习页能凑一页。
List<PracticeQuestion> getQuestions(String subject, String knowledge) {
  final subjectBank = questionBank[subject];
  if (subjectBank == null) return [];

  final picked = List<PracticeQuestion>.from(subjectBank[knowledge] ?? []);
  if (picked.length >= 3) return picked.sublist(0, 3);

  // 不足3道时，从同学科其他知识点补题（专一知识点优先）
  for (final entry in subjectBank.entries) {
    if (entry.key == knowledge) continue;
    for (final q in entry.value) {
      if (picked.length >= 3) break;
      if (!picked.contains(q)) picked.add(q);
    }
    if (picked.length >= 3) break;
  }
  return picked;
}
