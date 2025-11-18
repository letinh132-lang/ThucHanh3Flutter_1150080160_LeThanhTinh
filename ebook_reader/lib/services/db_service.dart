import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DbService {
  DbService._();
  static final instance = DbService._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, 'reader_settings.db');
    // bump DB version to 2 so we can create new tables for older installs
    _db = await openDatabase(
      path,
      version: 2,
      onCreate: (db, v) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS reader_settings (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            book_id TEXT UNIQUE,
            last_page INTEGER,
            font_size REAL,
            dark_mode INTEGER
          )
        ''');
        await db.execute('''
          CREATE TABLE IF NOT EXISTS bookmarks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            book_id TEXT,
            page INTEGER,
            UNIQUE(book_id, page)
          )
        ''');

        await db.execute('''
          CREATE TABLE IF NOT EXISTS highlights (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            book_id TEXT,
            page INTEGER,
            text TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // If upgrading from version 1 to 2, create the new tables
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS bookmarks (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              book_id TEXT,
              page INTEGER,
              UNIQUE(book_id, page)
            )
          ''');

          await db.execute('''
            CREATE TABLE IF NOT EXISTS highlights (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              book_id TEXT,
              page INTEGER,
              text TEXT
            )
          ''');
        }
      },
    );
    return _db!;
  }

  Future<Map<String, dynamic>?> getSettings(String bookId) async {
    final db = await database;
    final res = await db.query("reader_settings",
        where: "book_id=?", whereArgs: [bookId], limit: 1);
    if (res.isEmpty) return null;
    return res.first;
  }

  Future<void> upsert(String bookId, int page, double size, bool dark) async {
    final db = await database;
    await db.insert(
      "reader_settings",
      {
        "book_id": bookId,
        "last_page": page,
        "font_size": size,
        "dark_mode": dark ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<int>> getBookmarks(String bookId) async {
    final db = await database;
    final res =
        await db.query('bookmarks', where: 'book_id=?', whereArgs: [bookId]);
    return res.map((r) => (r['page'] as int)).toList();
  }

  Future<void> addBookmark(String bookId, int page) async {
    final db = await database;
    await db.insert('bookmarks', {'book_id': bookId, 'page': page},
        conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> removeBookmark(String bookId, int page) async {
    final db = await database;
    await db.delete('bookmarks',
        where: 'book_id=? AND page=?', whereArgs: [bookId, page]);
  }

  Future<List<Map<String, dynamic>>> getHighlights(String bookId) async {
    final db = await database;
    final res =
        await db.query('highlights', where: 'book_id=?', whereArgs: [bookId]);
    return res.map((r) => r).toList();
  }

  Future<void> addHighlight(String bookId, int page, String text) async {
    final db = await database;
    await db
        .insert('highlights', {'book_id': bookId, 'page': page, 'text': text});
  }

  Future<void> removeHighlight(String bookId, int page, String text) async {
    final db = await database;
    await db.delete('highlights',
        where: 'book_id=? AND page=? AND text=?',
        whereArgs: [bookId, page, text]);
  }

  Future<List<Map<String, dynamic>>> getAllBookmarks() async {
    final db = await database;
    final res = await db.query('bookmarks');
    return res.map((r) => r).toList();
  }
}
