import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbHelper {
  static final DbHelper _instance = DbHelper._internal();
  factory DbHelper() => _instance;
  DbHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // =====================================================
  // ✅ INISIALISASI DATABASE
  // =====================================================
  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'agritom.db');
    return await openDatabase(
      path,
      version: 11,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onOpen: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  // =====================================================
  // ✅ BUAT TABEL SAAT PERTAMA KALI
  // =====================================================
  Future<void> _onCreate(Database db, int version) async {
    // USERS
    await db.execute(''' 
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        email TEXT UNIQUE,
        password TEXT,
        address TEXT,
        active INTEGER DEFAULT 1,
        isAdmin INTEGER DEFAULT 0,
        avatar TEXT
      )
    ''');

    // PRODUCTS
    await db.execute(''' 
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        image TEXT,
        price REAL,
        category TEXT,
        stock INTEGER DEFAULT 0
      )
    ''');

    // ORDERS (Updated to include created_at)
    await db.execute(''' 
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER,
        productName TEXT,
        quantity INTEGER,
        total REAL,
        paymentMethod TEXT,
        address TEXT,
        status TEXT DEFAULT 'Baru',
        created_at TEXT,  -- Added 'created_at' column
        FOREIGN KEY(userId) REFERENCES users(id) ON DELETE SET NULL
      )
    ''');

    // ORDER STATUS
    await db.execute(''' 
      CREATE TABLE order_status (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        orderId INTEGER,
        status TEXT,
        datetime TEXT,
        note TEXT,
        FOREIGN KEY(orderId) REFERENCES orders(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('CREATE INDEX IF NOT EXISTS idx_order_status_orderId ON order_status(orderId)');
  }

  // =====================================================
  // ✅ UPGRADE DATABASE
  // =====================================================
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 11) {
      try { await db.execute('ALTER TABLE users ADD COLUMN address TEXT'); } catch (_) {}
      try { await db.execute('ALTER TABLE users ADD COLUMN avatar TEXT'); } catch (_) {}
      try { await db.execute('ALTER TABLE orders ADD COLUMN userId INTEGER'); } catch (_) {}
      try { await db.execute('ALTER TABLE orders ADD COLUMN address TEXT'); } catch (_) {}
      try { await db.execute('ALTER TABLE orders ADD COLUMN status TEXT DEFAULT "Baru"'); } catch (_) {}
      try { await db.execute('ALTER TABLE orders ADD COLUMN created_at TEXT'); } catch (_) {} // Add 'created_at'
      try { await db.execute('ALTER TABLE products ADD COLUMN stock INTEGER DEFAULT 0'); } catch (_) {}
      try { await db.execute('ALTER TABLE products ADD COLUMN image TEXT'); } catch (_) {}
    }
  }

  // =====================================================
  // 👥 USERS CRUD
  // =====================================================
  Future<int> insertUser(Map<String, dynamic> user) async {
    final db = await database;
    return await db.insert('users', user);
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;
    return await db.query('users', orderBy: 'id DESC');
  }

  Future<Map<String, dynamic>?> getUserById(int id) async {
    final db = await database;
    final res = await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
    return res.isNotEmpty ? res.first : null;
  }

  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;
    final res = await db.query('users', where: 'email = ?', whereArgs: [email], limit: 1);
    return res.isNotEmpty ? res.first : null;
  }

  Future<int> updateUserProfile(int id, String name, String email, String address) async {
    final db = await database;
    return await db.update(
      'users',
      {'name': name, 'email': email, 'address': address},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateUserPassword(int id, String newPassword) async {
    final db = await database;
    return await db.update('users', {'password': newPassword}, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateUserActive(int id, bool active) async {
    final db = await database;
    return await db.update('users', {'active': active ? 1 : 0}, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteUserById(int id) async {
    final db = await database;
    return await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  // =====================================================
  // 📦 PRODUCTS CRUD
  // =====================================================
  Future<int> insertProduct(Map<String, dynamic> product) async {
    final db = await database;
    return await db.insert('products', product);
  }

  Future<List<Map<String, dynamic>>> getAllProducts() async {
    final db = await database;
    return await db.query('products', orderBy: 'id DESC');
  }

  Future<int> updateProduct(int id, Map<String, dynamic> product) async {
    final db = await database;
    return await db.update('products', product, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteProductById(int id) async {
    final db = await database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, dynamic>?> getProductById(int id) async {
    final db = await database;
    final res = await db.query('products', where: 'id = ?', whereArgs: [id], limit: 1);
    return res.isNotEmpty ? res.first : null;
  }

  // =====================================================
  // ⭐ PRODUK: FILTER STOK & KATEGORI
  // =====================================================
  Future<List<Map<String, dynamic>>> getAvailableProducts() async {
    final db = await database;
    return await db.query(
      'products',
      where: 'stock > 0',
      orderBy: 'id DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getAvailableProductsByCategory(String category) async {
    final db = await database;
    return await db.query(
      'products',
      where: 'stock > 0 AND category = ?',
      whereArgs: [category],
      orderBy: 'id DESC',
    );
  }

  // FUNGSI PERBAIKAN KATEGORI
  Future<void> fixOldProductCategories() async {
    final db = await database;
    await db.update(
      'products',
      {'category': 'Umum'},
      where: 'category IS NULL OR category = ?',
      whereArgs: [''],
    );
  }

  // =====================================================
  // 🧾 ORDERS CRUD
  // =====================================================
  Future<int> insertOrder(Map<String, dynamic> order) async {
    final db = await database;
    return await db.insert('orders', order);
  }

  Future<int> insertOrderWithInitialStatus(Map<String, dynamic> order, Map<String, dynamic> initialStatus) async {
    final db = await database;
    return await db.transaction<int>((txn) async {
      final int orderId = await txn.insert('orders', order);
      initialStatus['orderId'] = orderId;
      await txn.insert('order_status', initialStatus);
      return orderId;
    });
  }

  Future<List<Map<String, dynamic>>> getAllOrders() async {
    final db = await database;
    return await db.query('orders', orderBy: 'id DESC');
  }

  Future<Map<String, dynamic>?> getOrderById(int id) async {
    final db = await database;
    final res = await db.query('orders', where: 'id = ?', whereArgs: [id], limit: 1);
    return res.isNotEmpty ? res.first : null;
  }

  // FUNGSI DELETE ORDER
  Future<int> deleteOrder(int id) async {
    final db = await database;
    return await db.delete('orders', where: 'id = ?', whereArgs: [id]);
  }

  // =====================================================
  // 📜 ORDER STATUS
  // =====================================================
  Future<int> insertOrderStatus(Map<String, dynamic> status) async {
    final db = await database;
    return await db.insert('order_status', status);
  }

  Future<List<Map<String, dynamic>>> getOrderStatuses(int orderId) async {
    final db = await database;
    return await db.query(
      'order_status',
      where: 'orderId = ?',
      whereArgs: [orderId],
      orderBy: 'datetime ASC',
    );
  }

  Future<int> updateOrderStatus(int orderId, String status) async {
    final db = await database;
    return await db.update('orders', {'status': status},
        where: 'id = ?', whereArgs: [orderId]);
  }

  // =====================================================
  // 🔎 PESANAN BARU UNTUK ADMIN
  // =====================================================
  Future<int> getNewOrdersCount() async {
    final db = await database;
    final res = await db.rawQuery(
        "SELECT COUNT(*) as total FROM orders WHERE status = 'Baru'");
    return Sqflite.firstIntValue(res) ?? 0;
  }

  // =====================================================
  // 🔗 JOIN orders + users
  // =====================================================
  Future<List<Map<String, dynamic>>> getOrdersWithUserInfo() async {
    final db = await database;
    return await db.rawQuery(''' 
      SELECT 
        o.*, 
        u.id AS userId,
        u.name AS userName, 
        u.email AS userEmail, 
        COALESCE(o.address, u.address, '-') AS userAddress 
      FROM orders o 
      LEFT JOIN users u ON o.userId = u.id 
      ORDER BY o.id DESC
    ''');
  }

  // =====================================================
  // 🧹 CLOSE DATABASE
  // =====================================================
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}

