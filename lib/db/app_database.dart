import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/user_model.dart';

class AppDatabase {
  static final AppDatabase _instance = AppDatabase._internal();
  factory AppDatabase() => _instance;
  AppDatabase._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB('financas.db');
    return _db!;
  }

  Future<Database> _initDB(String fileName) async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, fileName);
    return await openDatabase(path, version: 3, onCreate: _onCreate, onUpgrade: _onUpgrade);
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        color TEXT,
        isExpenseCategory INTEGER NOT NULL DEFAULT 1
      );
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        isExpense INTEGER NOT NULL,
        categoryId INTEGER NOT NULL,
        date TEXT NOT NULL,
        FOREIGN KEY (categoryId) REFERENCES categories(id)
      );
    ''');

    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        passwordHash TEXT NOT NULL,
        salt TEXT NOT NULL,
        securityQuestion TEXT NOT NULL,
        securityAnswerHash TEXT NOT NULL
      );
    ''');

    await db.insert('categories', {'name': 'Alimentação', 'color': '#FF6B6B', 'isExpenseCategory': 1});
    await db.insert('categories', {'name': 'Transporte', 'color': '#4ECDC4', 'isExpenseCategory': 1});
    await db.insert('categories', {'name': 'Casa', 'color': '#FFA07A', 'isExpenseCategory': 1});
    await db.insert('categories', {'name': 'Lazer', 'color': '#BB8FCE', 'isExpenseCategory': 1});
    await db.insert('categories', {'name': 'Salário', 'color': '#52B788', 'isExpenseCategory': 0});
    await db.insert('categories', {'name': 'Freelance', 'color': '#2A9D8F', 'isExpenseCategory': 0});
    await db.insert('categories', {'name': 'Investimentos', 'color': '#F4A261', 'isExpenseCategory': 0});
    await db.insert('categories', {'name': 'Vendas', 'color': '#E76F51', 'isExpenseCategory': 0});
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE categories ADD COLUMN isExpenseCategory INTEGER NOT NULL DEFAULT 1');
    }
  }

  // ==============================
  // CRUD de Categorias
  // ==============================
  Future<int> insertCategory(CategoryModel cat) async {
    final db = await database;
    return await db.insert('categories', cat.toMap());
  }

  Future<List<CategoryModel>> getCategories() async {
    final db = await database;
    final res = await db.query('categories', orderBy: 'name');
    return res.map((m) => CategoryModel.fromMap(m)).toList();
  }

  Future<List<CategoryModel>> getExpenseCategories() async {
    final db = await database;
    final res = await db.query('categories', where: 'isExpenseCategory = ?', whereArgs: [1], orderBy: 'name');
    return res.map((m) => CategoryModel.fromMap(m)).toList();
  }

  Future<List<CategoryModel>> getIncomeCategories() async {
    final db = await database;
    final res = await db.query('categories', where: 'isExpenseCategory = ?', whereArgs: [0], orderBy: 'name');
    return res.map((m) => CategoryModel.fromMap(m)).toList();
  }

  Future<int> deleteCategory(int id) async {
    final db = await database;
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // ==============================
  // CRUD de Transações
  // ==============================
  Future<int> insertTransaction(TransactionModel t) async {
    final db = await database;
    return await db.insert('transactions', t.toMap());
  }

  Future<int> updateTransaction(TransactionModel t) async {
    final db = await database;
    return await db.update('transactions', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    final db = await database;
    final res = await db.query('transactions', orderBy: 'date DESC');
    return res.map((m) => TransactionModel.fromMap(m)).toList();
  }

  Future<List<TransactionModel>> getIncomeTransactions() async {
    final db = await database;
    final res = await db.query('transactions', where: 'isExpense = ?', whereArgs: [0], orderBy: 'date DESC');
    return res.map((m) => TransactionModel.fromMap(m)).toList();
  }

  Future<List<TransactionModel>> getExpenseTransactions() async {
    final db = await database;
    final res = await db.query('transactions', where: 'isExpense = ?', whereArgs: [1], orderBy: 'date DESC');
    return res.map((m) => TransactionModel.fromMap(m)).toList();
  }

  // ==============================
  // CRUD de Usuários
  // ==============================
  Future<int> insertUser(UserModel u) async {
    final db = await database;
    return await db.insert('users', u.toMap());
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final db = await database;
    final res = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (res.isEmpty) return null;
    return UserModel.fromMap(res.first);
  }

  Future<UserModel?> getUserById(int id) async {
    final db = await database;
    final res = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (res.isEmpty) return null;
    return UserModel.fromMap(res.first);
  }

  Future<int> updateUserPassword(int id, String newHash, String newSalt) async {
    final db = await database;
    return await db.update('users', {'passwordHash': newHash, 'salt': newSalt}, where: 'id = ?', whereArgs: [id]);
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}