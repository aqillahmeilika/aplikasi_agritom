import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../theme.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final DbHelper _db = DbHelper();

  int totalUsers = 0;
  int totalProducts = 0;
  int totalOrders = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _loading = true);
    final users = await _db.getAllUsers();
    final products = await _db.getAllProducts();
    final orders = await _db.getAllOrders();

    setState(() {
      totalUsers = users.length;
      totalProducts = products.length;
      totalOrders = orders.length;
      _loading = false;
    });
  }

  Widget _buildStatCard(String title, int value, Color color, IconData icon) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: color.withOpacity(0.9),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: Colors.white.withOpacity(0.3),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                          fontWeight: FontWeight.w500)),
                  Text(
                    '$value',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppTheme.red;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primary,
        title: const Text('Admin Dashboard'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _loadDashboardData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      backgroundColor: Colors.grey.shade100,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboardData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildStatCard('Total Pengguna', totalUsers, Colors.blue, Icons.people_alt),
                  _buildStatCard('Total Produk', totalProducts, Colors.green, Icons.shopping_bag),
                  _buildStatCard('Total Pesanan', totalOrders, Colors.orange, Icons.receipt_long),
                  const SizedBox(height: 24),
                  Text(
                    'Navigasi Cepat',
                    style: AppTheme.body(16, FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  _buildMenuButton(context, Icons.people, 'Kelola Pengguna', '/admin-users'),
                  _buildMenuButton(context, Icons.shopping_basket, 'Kelola Produk', '/admin-products'),
                  _buildMenuButton(context, Icons.receipt, 'Kelola Transaksi', '/admin-orders'),
                ],
              ),
            ),
    );
  }

  Widget _buildMenuButton(BuildContext context, IconData icon, String label, String route) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          minimumSize: const Size.fromHeight(56),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () => Navigator.pushNamed(context, route),
        icon: Icon(icon, color: AppTheme.red),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}
