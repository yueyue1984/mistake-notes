import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/mistake.dart';

/// 本地数据库封装（存储层）
/// V1 全部数据存在手机本地，不联网、不需要后端。
class DatabaseHelper {
  DatabaseHelper._();                       // 私有构造，保证单例
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'mistakes.db';
  static const _table = 'mistakes';
  Database? _db;

  /// 打开数据库（第一次会自动建表）
  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    _db = await openDatabase(
      join(dbPath, _dbName),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            subject TEXT NOT NULL,
            knowledge TEXT NOT NULL,
            cause TEXT NOT NULL,
            image_path TEXT,
            question TEXT,
            my_answer TEXT,
            correct_answer TEXT,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  /// 新增一条错题，返回新记录的主键
  Future<int> insert(Mistake mistake) async {
    final db = await database;
    return db.insert(_table, mistake.toMap());
  }

  /// 查询全部错题，按录入时间倒序（最新的在最前）
  Future<List<Mistake>> queryAll() async {
    final db = await database;
    final rows = await db.query(_table, orderBy: 'created_at DESC');
    return rows.map((row) => Mistake.fromMap(row)).toList();
  }

  /// 删除一条错题
  Future<int> delete(int id) async {
    final db = await database;
    return db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  /// 按错因统计数量，返回形如 {'计算失误': 3, '概念不清': 5}
  Future<Map<String, int>> countByCause() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT cause, COUNT(*) AS count FROM $_table GROUP BY cause',
    );
    return {
      for (final row in rows) row['cause'] as String: row['count'] as int,
    };
  }

  /// 按知识点统计数量（用于找薄弱知识点）
  Future<Map<String, int>> countByKnowledge() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT knowledge, COUNT(*) AS count FROM $_table GROUP BY knowledge ORDER BY count DESC',
    );
    return {
      for (final row in rows) row['knowledge'] as String: row['count'] as int,
    };
  }

  /// 错题总数
  Future<int> countAll() async {
    final db = await database;
    final rows = await db.rawQuery('SELECT COUNT(*) AS count FROM $_table');
    return rows.first['count'] as int;
  }
}
