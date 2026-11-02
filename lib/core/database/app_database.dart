import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../../data/models/category_model.dart';
import '../../data/models/account_model.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._init();
  static Database? _database;

  AppDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('masroofaty.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Categories Table
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name_ar TEXT NOT NULL,
        name_en TEXT NOT NULL,
        icon_key TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        type TEXT NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // 2. Accounts Table
    await db.execute('''
      CREATE TABLE accounts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        balance REAL NOT NULL DEFAULT 0.0,
        initial_balance REAL NOT NULL DEFAULT 0.0,
        icon_key TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // 3. Transactions Table
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        category_id TEXT NOT NULL,
        account_id TEXT NOT NULL,
        to_account_id TEXT,
        date TEXT NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // 4. Budgets Table
    await db.execute('''
      CREATE TABLE budgets (
        id TEXT PRIMARY KEY,
        category_id TEXT NOT NULL,
        amount REAL NOT NULL,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL,
        alert_threshold REAL NOT NULL DEFAULT 0.8
      )
    ''');

    // 5. Debts Table
    await db.execute('''
      CREATE TABLE debts (
        id TEXT PRIMARY KEY,
        person_name TEXT NOT NULL,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        paid_amount REAL NOT NULL DEFAULT 0.0,
        due_date TEXT,
        note TEXT,
        status TEXT NOT NULL DEFAULT 'active',
        created_at TEXT NOT NULL
      )
    ''');

    // 6. Savings Goals Table
    await db.execute('''
      CREATE TABLE saving_goals (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        target_amount REAL NOT NULL,
        current_amount REAL NOT NULL DEFAULT 0.0,
        target_date TEXT,
        icon_key TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Populate Default Data
    await _seedDefaultCategories(db);
    await _seedDefaultAccounts(db);
  }

  Future<void> _seedDefaultCategories(Database db) async {
    final defaultCategories = [
      // Expense Categories
      const CategoryModel(
        id: 'cat_food',
        nameAr: 'طعام ومشروبات',
        nameEn: 'Food & Drinks',
        iconKey: 'food',
        colorValue: 0xFFEF4444, // Red
        type: 'expense',
        isDefault: true,
      ),
      const CategoryModel(
        id: 'cat_groceries',
        nameAr: 'بقالة وتموين',
        nameEn: 'Groceries',
        iconKey: 'groceries',
        colorValue: 0xFFF97316, // Orange
        type: 'expense',
        isDefault: true,
      ),
      const CategoryModel(
        id: 'cat_transport',
        nameAr: 'مواصلات ووقود',
        nameEn: 'Transport',
        iconKey: 'transport',
        colorValue: 0xFF0284C7, // Blue
        type: 'expense',
        isDefault: true,
      ),
      const CategoryModel(
        id: 'cat_housing',
        nameAr: 'إيجار وسكن',
        nameEn: 'Housing & Rent',
        iconKey: 'housing',
        colorValue: 0xFF8B5CF6, // Purple
        type: 'expense',
        isDefault: true,
      ),
      const CategoryModel(
        id: 'cat_bills',
        nameAr: 'فواتير واشتراكات',
        nameEn: 'Bills & Utilities',
        iconKey: 'bills',
        colorValue: 0xFF0D9488, // Teal
        type: 'expense',
        isDefault: true,
      ),
      const CategoryModel(
        id: 'cat_shopping',
        nameAr: 'تسوق وملابس',
        nameEn: 'Shopping',
        iconKey: 'shopping',
        colorValue: 0xFFEC4899, // Pink
        type: 'expense',
        isDefault: true,
      ),
      const CategoryModel(
        id: 'cat_health',
        nameAr: 'صحة وعلاج',
        nameEn: 'Health & Medical',
        iconKey: 'health',
        colorValue: 0xFF10B981, // Emerald
        type: 'expense',
        isDefault: true,
      ),
      const CategoryModel(
        id: 'cat_cafe',
        nameAr: 'كافيهات وترفيه',
        nameEn: 'Cafe & Entertainment',
        iconKey: 'cafe',
        colorValue: 0xFFD97706, // Amber
        type: 'expense',
        isDefault: true,
      ),
      const CategoryModel(
        id: 'cat_other_expense',
        nameAr: 'مصاريف أخرى',
        nameEn: 'Other Expense',
        iconKey: 'other_expense',
        colorValue: 0xFF64748B, // Slate
        type: 'expense',
        isDefault: true,
      ),

      // Income Categories
      const CategoryModel(
        id: 'cat_salary',
        nameAr: 'راتب شهري',
        nameEn: 'Monthly Salary',
        iconKey: 'salary',
        colorValue: 0xFF10B981, // Green
        type: 'income',
        isDefault: true,
      ),
      const CategoryModel(
        id: 'cat_freelance',
        nameAr: 'عمل حر / مستقل',
        nameEn: 'Freelance',
        iconKey: 'freelance',
        colorValue: 0xFF0284C7, // Blue
        type: 'income',
        isDefault: true,
      ),
      const CategoryModel(
        id: 'cat_investment',
        nameAr: 'أرباح واستثمار',
        nameEn: 'Investment',
        iconKey: 'investment',
        colorValue: 0xFF8B5CF6, // Purple
        type: 'income',
        isDefault: true,
      ),
      const CategoryModel(
        id: 'cat_other_income',
        nameAr: 'دخل إضافي',
        nameEn: 'Other Income',
        iconKey: 'other_income',
        colorValue: 0xFF14B8A6, // Teal
        type: 'income',
        isDefault: true,
      ),
    ];

    for (final cat in defaultCategories) {
      await db.insert('categories', cat.toMap());
    }
  }

  Future<void> _seedDefaultAccounts(Database db) async {
    final defaultAccounts = [
      const AccountModel(
        id: 'acc_cash',
        name: 'محفظة كاش',
        type: 'cash',
        balance: 0.0,
        initialBalance: 0.0,
        iconKey: 'cash',
        colorValue: 0xFF10B981,
        isDefault: true,
      ),
      const AccountModel(
        id: 'acc_bank',
        name: 'حساب بنكي',
        type: 'bank',
        balance: 0.0,
        initialBalance: 0.0,
        iconKey: 'bank',
        colorValue: 0xFF0284C7,
        isDefault: false,
      ),
      const AccountModel(
        id: 'acc_wallet',
        name: 'محفظة رقمية (إنستاباي / كاش)',
        type: 'wallet',
        balance: 0.0,
        initialBalance: 0.0,
        iconKey: 'wallet',
        colorValue: 0xFF8B5CF6,
        isDefault: false,
      ),
    ];

    for (final acc in defaultAccounts) {
      await db.insert('accounts', acc.toMap());
    }
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}

