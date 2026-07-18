import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'phone_store.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        shop_name TEXT,
        shop_address TEXT,
        shop_phone TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Phones table
    await db.execute('''
      CREATE TABLE phones (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        brand TEXT NOT NULL,
        model TEXT NOT NULL,
        ram TEXT,
        storage TEXT,
        color TEXT,
        imei1 TEXT,
        imei2 TEXT,
        buying_price REAL NOT NULL,
        selling_price REAL NOT NULL,
        supplier TEXT,
        status TEXT NOT NULL DEFAULT 'available',
        notes TEXT,
        image_path TEXT,
        date_received TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Customers table
    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone_number TEXT,
        notes TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Sales table — with credit fields
    await db.execute('''
      CREATE TABLE sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        phone_id INTEGER NOT NULL,
        customer_id INTEGER NOT NULL,
        sale_price REAL NOT NULL,
        amount_paid REAL NOT NULL DEFAULT 0,
        credit_amount REAL NOT NULL DEFAULT 0,
        payment_method TEXT NOT NULL DEFAULT 'cash',
        warranty_months INTEGER DEFAULT 0,
        sale_date TEXT NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (phone_id) REFERENCES phones (id),
        FOREIGN KEY (customer_id) REFERENCES customers (id)
      )
    ''');

    // Phone history table
    await db.execute('''
      CREATE TABLE phone_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        phone_id INTEGER NOT NULL,
        action TEXT NOT NULL,
        description TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (phone_id) REFERENCES phones (id)
      )
    ''');

    // Credit payments table — records each payment towards a credit
    await db.execute('''
      CREATE TABLE credit_payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sale_id INTEGER NOT NULL,
        customer_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        note TEXT,
        paid_at TEXT NOT NULL,
        FOREIGN KEY (sale_id) REFERENCES sales (id),
        FOREIGN KEY (customer_id) REFERENCES customers (id)
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add credit fields to existing sales table
      await db.execute(
          'ALTER TABLE sales ADD COLUMN amount_paid REAL NOT NULL DEFAULT 0');
      await db.execute(
          'ALTER TABLE sales ADD COLUMN credit_amount REAL NOT NULL DEFAULT 0');

      // Create credit payments table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS credit_payments (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          sale_id INTEGER NOT NULL,
          customer_id INTEGER NOT NULL,
          amount REAL NOT NULL,
          note TEXT,
          paid_at TEXT NOT NULL,
          FOREIGN KEY (sale_id) REFERENCES sales (id),
          FOREIGN KEY (customer_id) REFERENCES customers (id)
        )
      ''');

      // Fix existing sales — set amount_paid = sale_price (all old sales were full payment)
      await db.execute(
          'UPDATE sales SET amount_paid = sale_price, credit_amount = 0');
    }
  }
}
