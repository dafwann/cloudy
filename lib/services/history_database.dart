import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/history_item.dart';

/// Layanan database SQLite (singleton) untuk menyimpan riwayat pencarian kota.
class HistoryDatabase {
  HistoryDatabase._();

  static final HistoryDatabase instance = HistoryDatabase._();

  static const String _dbName = 'riwayat.db';
  static const String _tableName = 'riwayat';

  Database? _database;

  /// Membuka database secara lazy jika belum diinisialisasi.
  Future<Database> get db async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: 1,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            kota TEXT NOT NULL,
            aqi INTEGER NOT NULL,
            waktu TEXT NOT NULL
          )
        ''');
      },
    );
  }

  /// Menghapus entri lama dengan nama kota yang sama lalu menyimpan entri baru.
  Future<int> insertOrReplace(HistoryItem item) async {
    final database = await db;
    return database.transaction((txn) async {
      await txn.delete(
        _tableName,
        where: 'LOWER(kota) = LOWER(?)',
        whereArgs: [item.kota.trim()],
      );
      final map = item.toMap()..remove('id');
      return txn.insert(_tableName, map);
    });
  }

  /// Mengambil maksimal 20 riwayat pencarian terbaru (urutan terbaru lebih dulu).
  Future<List<HistoryItem>> getAll() async {
    final database = await db;
    final rows = await database.query(
      _tableName,
      orderBy: 'id DESC',
      limit: 20,
    );
    return rows.map(HistoryItem.fromMap).toList();
  }

  /// Menghapus satu entri riwayat berdasarkan [id].
  Future<int> delete(int id) async {
    final database = await db;
    return database.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Menghapus seluruh entri riwayat dari tabel.
  Future<int> clearAll() async {
    final database = await db;
    return database.delete(_tableName);
  }
}
