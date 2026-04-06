// lib/services/product_service.dart
import 'package:sqflite/sqflite.dart';
import '../db/db_helper.dart';
import '../model/product.dart';

class StockException implements Exception {
  final String message;
  StockException(this.message);
  @override
  String toString() => message;
}

class ProductService {
  final DbHelper _db = DbHelper();

  /// Ambil semua produk dari database
  Future<List<Product>> getAllProducts() async {
    final data = await _db.getAllProducts();
    return data.map((e) => Product.fromMap(e)).toList();
  }

  /// Ambil 1 produk by id (UNTUK HALAMAN USER)
  Future<Product?> getById(int id) async {
    final db = await _db.database;
    final res = await db.query('products', where: 'id = ?', whereArgs: [id], limit: 1);
    if (res.isEmpty) return null;
    return Product.fromMap(res.first);
  }

  /// ✅ Ambil 1 produk by NAMA (fallback kalau id tidak tersedia)
  Future<Product?> getByName(String name) async {
    final db = await _db.database;
    final res = await db.query('products', where: 'name = ?', whereArgs: [name], limit: 1);
    if (res.isEmpty) return null;
    return Product.fromMap(res.first);
  }

  /// Ambil produk berdasarkan kategori (Tomat Segar / Olahan)
  Future<List<Product>> getProductsByCategory(String category) async {
    final db = await _db.database;
    final res =
        await db.query('products', where: 'category = ?', whereArgs: [category]);
    return res.map((e) => Product.fromMap(e)).toList();
  }

  /// Cari produk berdasarkan nama (untuk fitur pencarian)
  Future<List<Product>> searchProducts(String keyword) async {
    final db = await _db.database;
    final res = await db.query(
      'products',
      where: 'name LIKE ?',
      whereArgs: ['%$keyword%'],
    );
    return res.map((e) => Product.fromMap(e)).toList();
  }

  /// Tambahkan produk baru
  Future<int> addProduct(Product product) async {
    return await _db.insertProduct(product.toMap());
  }

  /// Update produk (mis. admin ubah stok/harga)
  Future<int> updateProduct(Product product) async {
    final db = await _db.database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// Hapus produk berdasarkan ID
  Future<int> deleteProduct(int id) async {
    final db = await _db.database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  /// Kurangi stok secara ATOMIK. return true jika berhasil (stok cukup)
  Future<bool> decreaseStockAtomic({required int id, required int qty}) async {
    final db = await _db.database;
    final rows = await db.rawUpdate(
      'UPDATE products SET stock = stock - ? WHERE id = ? AND stock >= ?',
      [qty, id, qty],
    );
    return rows == 1; // 1 = stok terpotong; 0 = stok tidak cukup/produk tidak ada
  }

  /// ✅ Versi by name (gunakan jika id tidak diketahui)
  /// Catatan: pastikan kolom 'name' unik agar tidak memotong banyak baris.
  Future<bool> decreaseStockByNameAtomic({required String name, required int qty}) async {
    final db = await _db.database;
    final rows = await db.rawUpdate(
      'UPDATE products SET stock = stock - ? WHERE name = ? AND stock >= ?',
      [qty, name, qty],
    );
    return rows == 1;
  }

  /// ✅ Tambah stok (mis. pembatalan order/retur)
  Future<bool> increaseStockAtomic({required int id, required int qty}) async {
    final db = await _db.database;
    final rows = await db.rawUpdate(
      'UPDATE products SET stock = stock + ? WHERE id = ?',
      [qty, id],
    );
    return rows == 1;
  }

  /// ✅ Helper: ambil stok cepat by id
  Future<int> getStockById(int id) async {
    final db = await _db.database;
    final r = await db.rawQuery('SELECT stock FROM products WHERE id = ? LIMIT 1', [id]);
    if (r.isEmpty) return 0;
    final v = r.first['stock'];
    return v is int ? v : int.tryParse('$v') ?? 0;
  }

  /// ✅ Helper: ambil stok cepat by name
  Future<int> getStockByName(String name) async {
    final db = await _db.database;
    final r = await db.rawQuery('SELECT stock FROM products WHERE name = ? LIMIT 1', [name]);
    if (r.isEmpty) return 0;
    final v = r.first['stock'];
    return v is int ? v : int.tryParse('$v') ?? 0;
  }
}
