import 'package:sqflite/sqflite.dart';
import '../db/db_helper.dart';
import '../model/order.dart';
import '../model/order_status.dart';

class StockException implements Exception {
  final String message;
  StockException(this.message);
  @override
  String toString() => message;
}

class ProductNotFound implements Exception {
  final String name;
  ProductNotFound(this.name);
  @override
  String toString() => 'Produk "$name" tidak ditemukan';
}

class OrderService {
  final DbHelper _db = DbHelper();

  // ======================================================
  // 🔥 CREATE ORDER MULTI PRODUK
  // ======================================================
  Future<int> createOrderAtomic(Order order) async {
    final db = await _db.database;

    return await db.transaction<int>((txn) async {
      // Format productName: "Tomat A|2, Tomat B|1, Tomat C|3"
      final List<String> rawItems = order.productName.split(',');

      final List<Map<String, dynamic>> items = rawItems.map((e) {
        final parts = e.trim().split('|');
        return {
          'name': parts[0].trim(),
          'qty': int.parse(parts[1].trim()),
        };
      }).toList();

      // 🔹 1) Cek stok semua item
      for (final item in items) {
        final rows = await txn.query(
          'products',
          columns: ['id', 'stock'],
          where: 'name = ?',
          whereArgs: [item['name']],
          limit: 1,
        );

        if (rows.isEmpty) throw ProductNotFound(item['name']);

        final available = rows.first['stock'] as int;
        final need = item['qty'] as int;

        if (available < need) {
          throw StockException(
              'Stok "${item['name']}" kurang (tersedia $available, butuh $need)');
        }

        // Kurangi stok
        await txn.update(
          'products',
          {'stock': available - need},
          where: 'id = ?',
          whereArgs: [rows.first['id']],
        );
      }

      // 🔹 2) Simpan order
      final orderMap = order.toMap()
        ..['status'] = 'Order Confirmed'
        ..['created_at'] = DateTime.now().toIso8601String();

      final int orderId = await txn.insert('orders', orderMap);

      // 🔹 3) Simpan status awal
      await txn.insert('order_status', {
        'orderId': orderId,
        'status': 'Order Confirmed',
        'datetime': DateTime.now().toIso8601String(),
        'note': 'Pesanan diterima',
      });

      return orderId;
    });
  }

  // Wrapper
  Future<int> createOrder(Order order) async {
    try {
      return await createOrderAtomic(order);
    } on StockException {
      rethrow;
    } on ProductNotFound {
      rethrow;
    } catch (e) {
      print('❌ createOrder error: $e');
      return -1;
    }
  }

  // ======================================================
  // 🔥 GET STATUS LIST BY ORDER
  // ======================================================
  Future<List<OrderStatus>> getStatusesByOrderId(int orderId) async {
    final raw = await _db.getOrderStatuses(orderId);
    return raw.map((e) => OrderStatus.fromMap(e)).toList();
  }

  // ======================================================
  // 🔥 ADD ORDER STATUS — WAJIB ADA UNTUK ADMIN PAGE
  // ======================================================
  Future<int> addOrderStatus(OrderStatus status) async {
    final db = await _db.database;

    try {
      return await db.insert('order_status', {
        'orderId': status.orderId,
        'status': status.status,
        'datetime': status.datetime.toIso8601String(),
        'note': status.note,
      });
    } catch (e) {
      print('❌ addOrderStatus error: $e');
      return -1;
    }
  }

  // ======================================================
  // 🔥 UPDATE STATUS UTAMA
  // ======================================================
  Future<int> updateOrderStatus(int orderId, String newStatus) async {
    final db = await _db.database;

    final res = await _db.updateOrderStatus(orderId, newStatus);

    if (res > 0) {
      await db.insert('order_status', {
        'orderId': orderId,
        'status': newStatus,
        'datetime': DateTime.now().toIso8601String(),
        'note': 'Status diperbarui menjadi $newStatus',
      });
    }

    return res;
  }

  // ======================================================
  // 🔥 DELETE ORDER
  // ======================================================
  Future<bool> deleteOrder(int orderId) async {
    final res = await _db.deleteOrder(orderId);
    return res > 0;
  }
}
