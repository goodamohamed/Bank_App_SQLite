import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';

class SqliteData {
  static Database? _database;

  Future<Database?> get db async {
    if (_database == null) {
      _database = await initializeDb();
      return _database;
    } else {
      return _database;
    }
  }
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        balance REAL NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE transfers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        from_user TEXT NOT NULL,
        to_user TEXT NOT NULL,
        amount REAL NOT NULL
      )
    ''');

    await _seedUsers(db);
  }
  
  Future<Database> initializeDb() async {
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
    }
    String path;
    if (kIsWeb) {
      path = 'banking.db';
    } else {
      final dbPath = await getDatabasesPath();
      path = join(dbPath, 'banking.db');
    }
    final db = await openDatabase(path, version: 1, onCreate: _onCreate);
    await _ensureSchema(db);
    return db;
  }

  Future<List<Map<String, dynamic>>> getData(String sql) async {
    Database? mydb = await db;
    if (mydb == null) return [];
    return await mydb.rawQuery(sql);
  }
  Future<int> insertData(String sql) async {
    Database? mydb = await db;
    if (mydb == null) return 0;
    int response = await mydb.rawInsert(sql);
    return response;
  }

  Future<int> updateData(String sql) async {
    Database? mydb = await db;
    if (mydb == null) return 0;
    int response = await mydb.rawUpdate(sql);
    return response;
    }
  Future<int> deleteData(String sql) async {
    Database? mydb = await db;
    if (mydb == null) return 0;
    int response = await mydb.rawDelete(sql);
    return response;
  }
  // for transfer money
  Future<bool> transferMoney(int fromId, int toId, double amount, String fromName, String toName) async {
    Database? mydb = await db;
    if (mydb == null) return false;
    
    try {
      return await mydb.transaction((txn) async {
        int updateFrom = await txn.rawUpdate(
          'UPDATE users SET balance = balance - ? WHERE id = ? AND balance >= ?',
          [amount, fromId, amount]
        );

        if (updateFrom == 0) return false;

        await txn.rawUpdate(
          'UPDATE users SET balance = balance + ? WHERE id = ?',
          [amount, toId]
        );

        await txn.rawInsert(
          'INSERT INTO transfers(from_user, to_user, amount) VALUES(?, ?, ?)',
          [fromName, toName, amount]
        );

        return true; 
      });
    } catch (e) {
      print("Error in transaction: $e");
      return false; 
    }
  }

  Future<void> _seedUsers(Database db) async {
    final users = [
      {'name': 'Alaa',   'email': 'alaa@bank.com',   'balance': 7200.0},
      {'name': 'Nadia',  'email': 'nadia@bank.com',  'balance': 5400.0},
      {'name': 'Khaled', 'email': 'khaled@bank.com', 'balance': 8300.0},
      {'name': 'Rania',  'email': 'rania@bank.com',  'balance': 6100.0},
      {'name': 'Tarek',  'email': 'tarek@bank.com',  'balance': 9100.0},
      {'name': 'Sami',   'email': 'sami@bank.com',   'balance': 4800.0},
      {'name': 'Layla',  'email': 'layla@bank.com',  'balance': 7600.0},
      {'name': 'Heba',   'email': 'heba@bank.com',   'balance': 3500.0},
      {'name': 'Yara',   'email': 'yara@bank.com',   'balance': 9950.0},
      {'name': 'Fares',  'email': 'fares@bank.com',  'balance': 6200.0},
    ];
    for (final u in users) {
      await db.insert('users', u);
    }
  }

  Future<void> _ensureSchema(Database db) async {
    final t = await db.rawQuery("SELECT name FROM sqlite_master WHERE type='table' AND name='users'");
    if (t.isEmpty) {
      await _onCreate(db, 1);
      return;
    }
    final cRes = await db.rawQuery('SELECT COUNT(*) as c FROM users');
    final c = (cRes.isNotEmpty ? cRes.first['c'] : 0) as int? ?? 0;
    if (c == 0) {
      await _seedUsers(db);
    }
  }
}
