import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/draft.dart';
import '../models/post.dart';
import '../models/user.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  Future<Database>? _opening;
  Future<Database> get database => _opening ??= _open();
  Future<Database> _open() async {
    final basePath = await getDatabasesPath();
    final path = join(basePath, 'profil_mahasiswa.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
 CREATE TABLE users(
 nim TEXT PRIMARY KEY,
 name TEXT NOT NULL,
 email TEXT NOT NULL,
 password TEXT NOT NULL,
 age INTEGER NOT NULL,
 role TEXT NOT NULL
 )
 ''');
        await db.execute('''
 CREATE TABLE posts_cache(
 id INTEGER PRIMARY KEY,
 user_id INTEGER NOT NULL,
 title TEXT NOT NULL,
 body TEXT NOT NULL
 )
 ''');
        await db.execute('''
 CREATE TABLE drafts(
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 title TEXT NOT NULL,
 body TEXT NOT NULL,
 created_at TEXT NOT NULL,
 synced INTEGER NOT NULL DEFAULT 0
 )
 ''');
      },
    );
  }

  // ---------- users ----------
  Future<void> insertUser(User user) async {
    final db = await database;
    await db.insert('users', user.toMap());
  }

  Future<List<User>> getUsers() async {
    final db = await database;
    final rows = await db.query('users', orderBy: 'rowid ASC');
    return rows.map(User.fromMap).toList();
  }

  Future<void> updateUser(User user) async {
    final db = await database;
    await db.update(
      'users',
      user.toMap(),
      where: 'nim = ?',
      whereArgs: [user.nim],
    );
  }

  // ---------- cache post ----------
  Future<void> replaceCachedPosts(List<Post> posts) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('posts_cache');
      final batch = txn.batch();
      for (final post in posts) {
        batch.insert('posts_cache', post.toMap());
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<Post>> getCachedPosts() async {
    final db = await database;
    final rows = await db.query('posts_cache', orderBy: 'id ASC');
    return rows.map(Post.fromMap).toList();
  }

  Future<int> clearCachedPosts() async {
    final db = await database;
    return db.delete('posts_cache');
  }

  Future<int> countCachedPosts() async {
    final db = await database;
    final rows = await db.rawQuery('SELECT COUNT(*) FROM posts_cache');
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  // ---------- draf ----------
  Future<int> insertDraft(Draft draft) async {
    final db = await database;
    final map = draft.toMap()..remove('id');
    return db.insert('drafts', map);
  }

  Future<List<Draft>> getPendingDrafts() async {
    final db = await database;
    final rows = await db.query(
      'drafts',
      where: 'synced = ?',
      whereArgs: [0],
      orderBy: 'id ASC',
    );
    return rows.map(Draft.fromMap).toList();
  }

  Future<int> markDraftSynced(int id) async {
    final db = await database;
    return db.update('drafts', {'synced': 1}, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countPendingDrafts() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) FROM drafts WHERE synced = 0',
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }
}
