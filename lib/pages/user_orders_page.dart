import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../services/auth_service.dart';
import 'order_status_detail_page.dart';
import '../theme.dart';

class UserOrdersPage extends StatefulWidget {
  const UserOrdersPage({super.key});

  @override
  State<UserOrdersPage> createState() => _UserOrdersPageState();
}

class _UserOrdersPageState extends State<UserOrdersPage> {
  final DbHelper _db = DbHelper();
  final AuthService _auth = AuthService();

  bool _loading = true;
  List<Map<String, dynamic>> _orders = [];
  List<Map<String, dynamic>> _filteredOrders = [];

  final TextEditingController _searchCtrl = TextEditingController();
  int? _userId;

  @override
  void initState() {
    super.initState();
    _loadUserOrders();
  }

  Future<void> _loadUserOrders() async {
    try {
      setState(() => _loading = true);

      final userId = await _auth.getUserId();

      if (userId == 0) {
        setState(() {
          _orders = [];
          _filteredOrders = [];
          _loading = false;
        });
        return;
      }

      _userId = userId;

      final db = await _db.database;
      final res = await db.query(
        'orders',
        where: 'userId = ?',
        whereArgs: [_userId],
        orderBy: 'id DESC',
      );

      setState(() {
        _orders = res;
        _filteredOrders = res; // default tampil semua
        _loading = false;
      });
    } catch (e) {
      debugPrint('❌ Error load user orders: $e');
      setState(() => _loading = false);
    }
  }

  // 🔍 FILTER FUNCTION
  void _filterOrders(String query) {
    final q = query.toLowerCase();

    setState(() {
      _filteredOrders = _orders.where((order) {
        final name = (order['productName'] ?? '').toLowerCase();
        final method = (order['paymentMethod'] ?? '').toLowerCase();
        final qty = (order['quantity'] ?? '').toString();
        final total = (order['total'] ?? '').toString();

        return name.contains(q) ||
            method.contains(q) ||
            qty.contains(q) ||
            total.contains(q);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppTheme.red;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pesanan Saya'),
        backgroundColor: primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUserOrders,
          ),
        ],
      ),
      backgroundColor: Colors.grey.shade100,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.red))
          : Column(
              children: [
                // 🔍 SEARCH BAR
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: _filterOrders,
                    decoration: InputDecoration(
                      hintText: "Cari pesanan...",
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: _filteredOrders.isEmpty
                      ? const Center(
                          child: Text(
                            'Tidak ada pesanan ditemukan.',
                            style: TextStyle(color: Colors.black54),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadUserOrders,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _filteredOrders.length,
                            itemBuilder: (context, i) {
                              final order = _filteredOrders[i];
                              return _OrderCard(order: order, color: primary);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Map<String, dynamic> order;
  final Color color;

  const _OrderCard({required this.order, required this.color});

  String formatCurrency(num value) {
    return 'Rp ${value.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    )}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        title: Text(
          order['productName'] ?? 'Produk tidak diketahui',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Qty: ${order['quantity']}'),
            Text('Total: ${formatCurrency(order['total'] ?? 0)}'),
            Text('Metode: ${order['paymentMethod']}'),
          ],
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 18, color: color),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OrderStatusDetailPage(orderId: order['id']),
            ),
          );
        },
      ),
    );
  }
}
