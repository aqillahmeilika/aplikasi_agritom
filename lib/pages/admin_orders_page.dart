// 📄 lib/pages/admin_orders_page.dart
import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../services/order_service.dart';
import '../model/order_status.dart';
import '../theme.dart';
import 'order_status_detail_page.dart';
import 'user_info_page.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  final DbHelper _dbHelper = DbHelper();
  final OrderService _orderService = OrderService();

  List<Map<String, dynamic>> _orders = [];
  bool _loading = true;

  final TextEditingController _searchCtrl = TextEditingController();
  String _filterQuery = '';

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() => _loading = true);
    try {
      final data = await _dbHelper.getOrdersWithUserInfo();
      setState(() {
        _orders = data;
        _loading = false;
      });
    } catch (e) {
      print("❌ Error load orders: $e");
      setState(() => _loading = false);
    }
  }

  // 🔹 UPDATE STATUS
  Future<void> _updateOrderStatus(int orderId, String status, String note) async {
    final newStatus = OrderStatus(
      orderId: orderId,
      status: status,
      datetime: DateTime.now(),
      note: note,
    );

    await _orderService.addOrderStatus(newStatus);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Pesanan #$orderId: $status')),
    );

    _loadOrders();
  }

  // 🔹 HAPUS ORDER
  Future<void> _deleteOrder(int orderId) async {
    await _dbHelper.deleteOrder(orderId);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Pesanan #$orderId dihapus')));
    _loadOrders();
  }

  // ==========================================================
  // 🔹 FIXED BOTTOM SHEET (scrollable, no overflow)
  // ==========================================================
  void _showActionSheet(Map<String, dynamic> order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // penting!
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (ctx, controller) {
            return SingleChildScrollView(
              controller: controller,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                    Container(
                      width: 50,
                      height: 5,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(50),
                      ),
                    ),

                    _buildActionItem(
                      icon: Icons.visibility,
                      color: Colors.black,
                      label: "Lihat Detail Pesanan",
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                OrderStatusDetailPage(orderId: order['id']),
                          ),
                        );
                      },
                    ),

                    _buildActionItem(
                      icon: Icons.person,
                      color: Colors.purple,
                      label: "Lihat Profil Pengguna",
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => UserInfoPage(
                              userId: order['userId'] ?? 0,
                              userName: order['userName'] ?? '',
                              userEmail: order['userEmail'] ?? '',
                              userAddress: order['userAddress'] ?? '',
                            ),
                          ),
                        );
                      },
                    ),

                    const Divider(),

                    _buildActionItem(
                      icon: Icons.verified,
                      color: Colors.green,
                      label: "Konfirmasi Pesanan",
                      onTap: () {
                        Navigator.pop(context);
                        _updateOrderStatus(order['id'], "Order Confirmed",
                            "Pesanan dikonfirmasi admin");
                      },
                    ),

                    _buildActionItem(
                      icon: Icons.settings,
                      color: Colors.orange,
                      label: "Proses Pesanan",
                      onTap: () {
                        Navigator.pop(context);
                        _updateOrderStatus(order['id'], "Order Processed",
                            "Pesanan sedang diproses");
                      },
                    ),

                    _buildActionItem(
                      icon: Icons.local_shipping,
                      color: Colors.blue,
                      label: "Kirim Pesanan",
                      onTap: () {
                        Navigator.pop(context);
                        _updateOrderStatus(order['id'], "On Delivery",
                            "Pesanan sedang dikirim");
                      },
                    ),

                    _buildActionItem(
                      icon: Icons.check_circle,
                      color: Colors.teal,
                      label: "Selesaikan Pesanan",
                      onTap: () {
                        Navigator.pop(context);
                        _updateOrderStatus(order['id'], "Order Completed",
                            "Pesanan selesai");
                      },
                    ),

                    _buildActionItem(
                      icon: Icons.cancel,
                      color: Colors.red,
                      label: "Batalkan Pesanan",
                      onTap: () {
                        Navigator.pop(context);
                        _updateOrderStatus(order['id'], "Cancelled",
                            "Pesanan dibatalkan admin");
                      },
                    ),

                    const Divider(),

                    _buildActionItem(
                      icon: Icons.delete_forever,
                      color: Colors.grey.shade800,
                      label: "Hapus Pesanan",
                      onTap: () async {
                        Navigator.pop(context);

                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text("Hapus Pesanan"),
                            content: Text(
                                'Hapus pesanan "${order['productName']}" dari database?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Batal'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text("Hapus",
                                    style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true) {
                          _deleteOrder(order['id']);
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildActionItem({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label, style: const TextStyle(fontSize: 15)),
      onTap: onTap,
    );
  }

  // 🔹 KARTU PESANAN
  Widget _buildOrderCard(Map<String, dynamic> order) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        title: Text(
          order['productName'] ?? 'Produk Tidak Dikenal',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Jumlah: ${order['quantity']} | Total: Rp${order['total']}"),
            Text("Metode: ${order['paymentMethod']}"),
            const SizedBox(height: 4),
            Text("Pemesan: ${order['userName'] ?? '-'}"),
            Text("Email: ${order['userEmail'] ?? '-'}"),
            Text("Alamat: ${order['userAddress'] ?? '-'}"),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: () => _showActionSheet(order),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppTheme.red;

    final filtered = _orders.where((order) {
      final q = _filterQuery.toLowerCase();
      return q.isEmpty ||
          (order['productName'] ?? '').toLowerCase().contains(q) ||
          (order['paymentMethod'] ?? '').toLowerCase().contains(q) ||
          (order['userName'] ?? '').toLowerCase().contains(q) ||
          (order['userEmail'] ?? '').toLowerCase().contains(q) ||
          (order['userAddress'] ?? '').toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: primary,
      appBar: AppBar(
        title: const Text("Kelola Transaksi"),
        centerTitle: true,
        backgroundColor: primary,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadOrders)
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadOrders,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: "Cari pesanan...",
                        prefixIcon: const Icon(Icons.search, color: Colors.red),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (v) =>
                          setState(() => _filterQuery = v.toLowerCase()),
                    ),
                  ),

                  Expanded(
                    child: filtered.isEmpty
                        ? const Center(
                            child: Text(
                              "Tidak ada pesanan ditemukan 😴",
                              style: TextStyle(color: Colors.white),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: filtered.length,
                            itemBuilder: (_, i) =>
                                _buildOrderCard(filtered[i]),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
