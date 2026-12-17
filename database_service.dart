import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class DatabaseService {
  static Database? _database;
  static const String _databaseName = 'audiosync.db';
  static const int _databaseVersion = 1;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String databasesPath;
    
    if (Platform.isAndroid) {
      databasesPath = await getDatabasesPath();
    } else {
      final appDir = await getApplicationDocumentsDirectory();
      databasesPath = appDir.path;
    }

    String dbPath = path.join(databasesPath, _databaseName);
    
    return await openDatabase(
      dbPath,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create Lessons table
    await db.execute('''
      CREATE TABLE Lessons (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        audio_path TEXT NOT NULL,
        pdf_path TEXT,
        source_text TEXT,
        duration REAL DEFAULT 0.0,
        created_at TEXT NOT NULL
      )
    ''');

    // Create Sentences table
    await db.execute('''
      CREATE TABLE Sentences (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        lesson_id INTEGER NOT NULL,
        text_english TEXT NOT NULL,
        text_persian TEXT,
        start_time REAL NOT NULL,
        end_time REAL NOT NULL,
        FOREIGN KEY (lesson_id) REFERENCES Lessons (id) ON DELETE CASCADE
      )
    ''');

    // Create Words table
    await db.execute('''
      CREATE TABLE Words (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sentence_id INTEGER NOT NULL,
        text TEXT NOT NULL,
        start_time REAL NOT NULL,
        end_time REAL NOT NULL,
        FOREIGN KEY (sentence_id) REFERENCES Sentences (id) ON DELETE CASCADE
      )
    ''');

    // Create ProcessingJobs table
    await db.execute('''
      CREATE TABLE ProcessingJobs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        lesson_id INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending',
        progress REAL DEFAULT 0.0,
        error_message TEXT,
        FOREIGN KEY (lesson_id) REFERENCES Lessons (id) ON DELETE CASCADE
      )
    ''');

    // Create indexes
    await db.execute('CREATE INDEX idx_lesson_id ON Sentences(lesson_id)');
    await db.execute('CREATE INDEX idx_sentence_id ON Words(sentence_id)');
    await db.execute('CREATE INDEX idx_job_lesson_id ON ProcessingJobs(lesson_id)');
  }

  // Lesson operations
  Future<int> insertLesson(Map<String, dynamic> lesson) async {
    final db = await database;
    return await db.insert('Lessons', lesson, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getLessons() async {
    final db = await database;
    return await db.query('Lessons', orderBy: 'created_at DESC');
  }

  Future<void> deleteLesson(int id) async {
    final db = await database;
    await db.delete('Lessons', where: 'id = ?', whereArgs: [id]);
  }

  // Sentence operations
  Future<int> insertSentence(Map<String, dynamic> sentence) async {
    final db = await database;
    return await db.insert('Sentences', sentence);
  }

  Future<List<Map<String, dynamic>>> getSentenceByLessonId(int lessonId) async {
    final db = await database;
    return await db.query(
      'Sentences',
      where: 'lesson_id = ?',
      whereArgs: [lessonId],
      orderBy: 'start_time ASC',
    );
  }

  Future<void> updateSentencePersian(int sentenceId, String persianText) async {
    final db = await database;
    await db.update(
      'Sentences',
      {'text_persian': persianText},
      where: 'id = ?',
      whereArgs: [sentenceId],
    );
  }

  // Word operations
  Future<int> insertWord(Map<String, dynamic> word) async {
    final db = await database;
    return await db.insert('Words', word);
  }

  Future<List<Map<String, dynamic>>> getWordsBySentenceId(int sentenceId) async {
    final db = await database;
    return await db.query(
      'Words',
      where: 'sentence_id = ?',
      whereArgs: [sentenceId],
      orderBy: 'start_time ASC',
    );
  }

  // ProcessingJob operations
  Future<int> insertProcessingJob(Map<String, dynamic> job) async {
    final db = await database;
    return await db.insert('ProcessingJobs', job);
  }

  Future<Map<String, dynamic>?> getProcessingJob(int lessonId) async {
    final db = await database;
    final results = await db.query(
      'ProcessingJobs',
      where: 'lesson_id = ?',
      whereArgs: [lessonId],
    );
    return results.isEmpty ? null : results.first;
  }

  Future<void> updateProcessingJob(int jobId, String status, double progress) async {
    final db = await database;
    await db.update(
      'ProcessingJobs',
      {'status': status, 'progress': progress},
      where: 'id = ?',
      whereArgs: [jobId],
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
