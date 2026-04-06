import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import 'package:flutter/services.dart';

class DatabaseViewerPage extends StatefulWidget {
  const DatabaseViewerPage({super.key});

  @override
  State<DatabaseViewerPage> createState() => _DatabaseViewerPageState();
}

class _DatabaseViewerPageState extends State<DatabaseViewerPage> {
  final DbHelper _db = DbHelper();
  bool _loading = true;
  Map<String, List<Map<String, dynamic>>> _data = {};

  @override
  void initState() {
    super.initState();
    _loadAllTables();
  }

  Future<void> _loadAllTables() async {
    final users = await _db.getAllUsers();
    final products = await _db.getAllProducts();
    final orders = await _db.getAllOrders();

    Map<int, List<Map<String, dynamic>>> statusesByOrder = {};
    for (var o in orders) {
      final orderId = o['id'] as int;
      final statuses = await _db.getOrderStatuses(orderId);
      statusesByOrder[orderId] = statuses;
    }

    setState(() {
      _data = {
        'users': users,
        'products': products,
        'orders': orders,
        'order_status': statusesByOrder.values.expand((x) => x).toList(),
      };
      _loading = false;
    });
  }

  Future<void> _copyAllToClipboard() async {
    final buffer = StringBuffer();
    _data.forEach((table, rows) {
      buffer.writeln('TABLE: $table (${rows.length})');
      for (final r in rows) {
        buffer.writeln(r.toString());
      }
      buffer.writeln('\n');
    });
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Database disalin ke clipboard')),
    );
  }

  Widget _buildTable(String title, List<Map<String, dynamic>> rows) {
    if (rows.isEmpty) return Text('$title: (kosong)');
    return ExpansionTile(
      title: Text('$title (${rows.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
      children: rows.map((row) {
        return ListTile(
          title: Text(row.toString()),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lihat Database Lengkap'),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: _copyAllToClipboard,
            tooltip: 'Copy DB ke Clipboard',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(10),
              children: [
                _buildTable('Users', _data['users'] ?? []),
                _buildTable('Products', _data['products'] ?? []),
                _buildTable('Orders', _data['orders'] ?? []),
                _buildTable('Order Status', _data['order_status'] ?? []),
              ],
            ),
    );
  }
}
