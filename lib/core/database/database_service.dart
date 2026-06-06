import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('pool_paisa.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS settings (
        key TEXT PRIMARY KEY NOT NULL,
        value TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS income_sources (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        wallet_type TEXT CHECK( wallet_type IN ('Cash', 'Digital') ) NOT NULL DEFAULT 'Digital',
        date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        wallet_type TEXT CHECK( wallet_type IN ('Cash', 'Digital') ) NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS bills (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        due_date TEXT NOT NULL,
        is_paid INTEGER NOT NULL DEFAULT 0,
        icon TEXT NOT NULL DEFAULT 'receipt'
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT NOT NULL UNIQUE,
        amount_limit REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS kameti_ledger (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        month_year TEXT NOT NULL,
        amount REAL NOT NULL,
        status TEXT CHECK( status IN ('Paid', 'Pending') ) NOT NULL DEFAULT 'Pending',
        kameti_name TEXT NOT NULL DEFAULT 'Main Kameti'
      )
    ''');

    // Initial inserts
    Batch batch = db.batch();
    batch.insert('settings', {'key': 'is_onboarded', 'value': 'false'});
    batch.insert('settings', {'key': 'home_name', 'value': 'Pool Paisa'});
    
    batch.insert('budgets', {'category': 'Groceries', 'amount_limit': 30000});
    batch.insert('budgets', {'category': 'Petrol', 'amount_limit': 10000});
    batch.insert('budgets', {'category': 'School Van', 'amount_limit': 5000});
    batch.insert('budgets', {'category': 'Survival', 'amount_limit': 40000});
    batch.insert('budgets', {'category': 'Flexible', 'amount_limit': 20000});
    
    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
