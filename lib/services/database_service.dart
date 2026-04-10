import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/memo.dart';

class DatabaseService {
  static const _dbName = 'voxtral.db';
  static const _dbVersion = 1;
  static const _tableMemos = 'memos';

  Database? _db;

  Future<Database> get db async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableMemos (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        audioPath TEXT NOT NULL,
        transcript TEXT,
        ttsAudioPath TEXT,
        detectedLanguage TEXT,
        voicePreset TEXT NOT NULL DEFAULT 'casual_female',
        createdAt INTEGER NOT NULL,
        durationMs INTEGER NOT NULL
      )
    ''');
  }

  Future<void> insertMemo(Memo memo) async {
    final database = await db;
    await database.insert(
      _tableMemos,
      memo.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateMemo(Memo memo) async {
    final database = await db;
    await database.update(
      _tableMemos,
      memo.toMap(),
      where: 'id = ?',
      whereArgs: [memo.id],
    );
  }

  Future<void> deleteMemo(String id) async {
    final database = await db;
    await database.delete(
      _tableMemos,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Memo>> getAllMemos() async {
    final database = await db;
    final maps = await database.query(
      _tableMemos,
      orderBy: 'createdAt DESC',
    );
    return maps.map(Memo.fromMap).toList();
  }

  Future<Memo?> getMemoById(String id) async {
    final database = await db;
    final maps = await database.query(
      _tableMemos,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Memo.fromMap(maps.first);
  }

  Future<void> close() async {
    final database = _db;
    if (database != null) {
      await database.close();
      _db = null;
    }
  }
}
