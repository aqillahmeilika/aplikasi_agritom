import 'package:flutter/material.dart';
import '../theme.dart';
import '../db/db_helper.dart';

class UserInfoPage extends StatefulWidget {
  final int userId;
  final String userName;
  final String userEmail;
  final String userAddress;

  const UserInfoPage({
    super.key,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userAddress,
  });

  @override
  State<UserInfoPage> createState() => _UserInfoPageState();
}

class _UserInfoPageState extends State<UserInfoPage> {
  final DbHelper _dbHelper = DbHelper();
  Map<String, dynamic>? _userData;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUserDetail();
  }

  Future<void> _loadUserDetail() async {
    try {
      setState(() => _loading = true);
      final user = await _dbHelper.getUserById(widget.userId);
      setState(() {
        _userData = user;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat data pengguna: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppTheme.red;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: primary,
        title: const Text('Informasi Pengguna'),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _userData == null
              ? const Center(
                  child: Text(
                    'Data pengguna tidak ditemukan 😢',
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: CircleAvatar(
                              radius: 45,
                              backgroundColor: primary,
                              child: const Icon(
                                Icons.person,
                                color: Colors.white,
                                size: 45,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          _buildInfoItem(
                            title: 'Nama Pengguna',
                            value:
                                _userData?['name'] ?? widget.userName,
                            color: primary,
                          ),
                          _buildInfoItem(
                            title: 'Email',
                            value:
                                _userData?['email'] ?? widget.userEmail,
                            color: primary,
                          ),
                          _buildInfoItem(
                            title: 'Alamat',
                            value:
                                _userData?['address'] ?? widget.userAddress,
                            color: primary,
                          ),
                          _buildInfoItem(
                            title: 'Status Akun',
                            value: (_userData?['active'] ?? 1) == 1
                                ? 'Aktif'
                                : 'Nonaktif',
                            color: primary,
                          ),
                          _buildInfoItem(
                            title: 'Tipe Akun',
                            value: (_userData?['isAdmin'] ?? 0) == 1
                                ? 'Admin'
                                : 'User',
                            color: primary,
                          ),

                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Muat Ulang'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blueAccent,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: _loadUserDetail,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }

  /// 🔹 Widget kecil untuk menampilkan setiap baris info
  Widget _buildInfoItem({
    required String title,
    required String value,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value.isNotEmpty ? value : '-',
            style: const TextStyle(fontSize: 15),
          ),
        ],
      ),
    );
  }
}
