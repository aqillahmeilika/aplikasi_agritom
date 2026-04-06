import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../services/auth_service.dart';
import '../theme.dart';

class UserOrdersDetailedPage extends StatefulWidget {
  const UserOrdersDetailedPage({super.key});

  @override
  State<UserOrdersDetailedPage> createState() => _UserOrdersDetailedPageState();
}

class _UserOrdersDetailedPageState extends State<UserOrdersDetailedPage> {
  final DbHelper _db = DbHelper();
  final AuthService _auth = AuthService();

  bool _loading = true;
  List<Map<String, dynamic>> _orders = [];
  List<Map<String, dynamic>> _filtered = [];

  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() => _loading = true);

    final session = await _auth.currentSession();
    final userId = session['user_id'];

    if (userId == null) {
      setState(() {
        _loading = false;
        _orders = [];
        _filtered = [];
      });
      return;
    }

    // Ambil semua pesanan user
    final orders = await _db.getAllOrders();
    final userOrders = orders.where((o) => o['userId'] == userId).toList();

    // Ambil status terakhir setiap order
    for (var order in userOrders) {
      final statuses = await _db.getOrderStatuses(order['id']);
      if (statuses.isNotEmpty) {
        order['latestStatus'] = statuses.last['status'];
        order['statusTime'] = statuses.last['datetime'];
        order['statusNote'] = statuses.last['note'];
      } else {
        order['latestStatus'] = 'Belum diproses';
        order['statusTime'] = '-';
        order['statusNote'] = '-';
      }
    }

    setState(() {
      _orders = userOrders;
      _filtered = userOrders;
      _loading = false;
    });
  }

  // 🔍 Filter pencarian
  void _filterOrders(String q) {
    q = q.toLowerCase();
    setState(() {
      _filtered = _orders.where((o) {
        return (o['productName'] ?? '').toLowerCase().contains(q) ||
            (o['latestStatus'] ?? '').toLowerCase().contains(q) ||
            (o['statusNote'] ?? '').toLowerCase().contains(q) ||
            (o['paymentMethod'] ?? '').toLowerCase().contains(q);
      }).toList();
    });
  }

  String _formatCurrency(num value) {
    return 'Rp ${value.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    )}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchCtrl,
          onChanged: _filterOrders,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "Cari pesanan...",
            hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
          ),
        ),
        backgroundColor: AppTheme.red,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadOrders),
        ],
      ),
      backgroundColor: Colors.grey.shade100,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _filtered.isEmpty
              ? const Center(child: Text("Tidak ada pesanan ditemukan 😴"))
              : RefreshIndicator(
                  onRefresh: _loadOrders,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filtered.length,
                    itemBuilder: (_, i) => _OrderDetailCard(order: _filtered[i]),
                  ),
                ),
    );
  }
}

class _OrderDetailCard extends StatelessWidget {
  final Map<String, dynamic> order;

  const _OrderDetailCard({required this.order});

  String _formatCurrency(num value) {
    return 'Rp ${value.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    )}';
  }

  @override
  Widget build(BuildContext context) {
    final status = order['latestStatus'] ?? 'Belum diproses';
    final color = _statusColor(status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Judul dan ID
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    order['productName'] ?? 'Produk tidak diketahui',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  'ID: ${order['id']}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Status
            Row(
              children: [
                Icon(Icons.circle, color: color, size: 12),
                const SizedBox(width: 6),
                Text(status,
                    style: TextStyle(fontWeight: FontWeight.bold, color: color)),
              ],
            ),
            const SizedBox(height: 6),

            Text('Jumlah: ${order['quantity']}'),
            Text('Total: ${_formatCurrency(order['total'] ?? 0)}'),
            Text('Metode: ${order['paymentMethod']}'),
            Text('Alamat: ${order['address'] ?? "-"}'),
            const SizedBox(height: 6),

            if (order['statusNote'] != '-' && order['statusNote'] != null)
              Text("Catatan: ${order['statusNote']}"),

            const SizedBox(height: 8),
            Text(
              'Terakhir diperbarui: ${order['statusTime'] ?? "-"}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'order confirmed':
        return Colors.green;
      case 'order processed':
        return Colors.orange;
      case 'on delivery':
        return Colors.blue;
      case 'order completed':
        return Colors.purple;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
