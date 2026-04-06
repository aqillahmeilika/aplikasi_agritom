// 📄 lib/pages/admin_users_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../db/db_helper.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import 'database_viewer_page.dart';

class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({Key? key}) : super(key: key);

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  final DbHelper _db = DbHelper();
  final AuthService _auth = AuthService();

  bool _loading = true;

  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _filteredUsers = [];
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  // ====================================================
  // 🔍 SEARCH FILTER
  // ====================================================
  void _filterUsers(String query) {
    final q = query.toLowerCase();
    setState(() {
      _filteredUsers = _users.where((u) {
        final name = (u['name'] ?? '').toString().toLowerCase();
        final email = (u['email'] ?? '').toString().toLowerCase();
        return name.contains(q) || email.contains(q);
      }).toList();
    });
  }

  // ====================================================
  // 🔄 LOAD USERS
  // ====================================================
  Future<void> _loadUsers() async {
    setState(() => _loading = true);

    final users = await _db.getAllUsers();

    setState(() {
      _users = users;
      _filteredUsers = users;
      _loading = false;
    });
  }

  // ====================================================
  // 🟢 / 🔴 TOGGLE ACTIVE
  // ====================================================
  Future<void> _toggleActive(int id, bool current) async {
    final ok = await _db.updateUserActive(id, !current);
    if (ok > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(!current ? 'User diaktifkan' : 'User dinonaktifkan')),
      );
      await _loadUsers();
    }
  }

  // ====================================================
  // 🔐 RESET PASSWORD
  // ====================================================
  Future<void> _resetPassword(int id, String email) async {
    final ctrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Reset password untuk $email'),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          decoration: const InputDecoration(hintText: 'Password baru'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan')),
        ],
      ),
    );

    if (ok != true) return;
    if (ctrl.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password minimal 6 karakter')),
      );
      return;
    }

    final res = await _auth.resetPasswordById(id, ctrl.text);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res ? 'Password berhasil direset' : 'Gagal reset password')),
    );
    await _loadUsers();
  }

  // ====================================================
  // 🗑 DELETE
  // ====================================================
  Future<void> _deleteUser(int id, String email) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus User'),
        content: Text('Yakin ingin hapus $email ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
        ],
      ),
    );

    if (ok != true) return;

    final rows = await _db.deleteUserById(id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(rows > 0 ? 'User dihapus' : 'Gagal menghapus')),
    );
    await _loadUsers();
  }

  // ====================================================
  // ⭐ JADIKAN ADMIN / HAPUS ADMIN
  // ====================================================
  Future<void> _toggleAdmin(int id, bool current) async {
    final db = await _db.database;
    await db.update(
      'users',
      {'isAdmin': current ? 0 : 1},
      where: 'id = ?',
      whereArgs: [id],
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(current ? 'Admin dicabut' : 'User dijadikan Admin')),
    );

    await _loadUsers();
  }

  // ====================================================
  // ➕ TAMBAH USER
  // ====================================================
  Future<void> _addUser() async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah User Baru'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama')),
              TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
              TextField(
                controller: passCtrl,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan')),
        ],
      ),
    );

    if (ok != true) return;

    if (nameCtrl.text.isEmpty || emailCtrl.text.isEmpty || passCtrl.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data tidak valid')),
      );
      return;
    }

    final res = await _auth.registerUser(nameCtrl.text, emailCtrl.text, passCtrl.text);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res > 0 ? 'User ditambahkan' : 'Gagal menambah')),
    );

    await _loadUsers();
  }

  // ====================================================
  // UI
  // ====================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Users", style: TextStyle(color: Colors.black)),
        backgroundColor: AppTheme.red,
        leading: const BackButton(color: Colors.black),
      ),
      backgroundColor: AppTheme.red,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black,
        child: const Icon(Icons.add),
        onPressed: _addUser,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 🔍 SEARCH BAR
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: "Cari nama atau email...",
                  prefixIcon: const Icon(Icons.search, color: Colors.black),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: _filterUsers,
              ),
            ),

            // LIST USER
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _loadUsers,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _filteredUsers.length,
                        itemBuilder: (_, i) {
                          final u = _filteredUsers[i];
                          final id = u['id'];
                          final name = u['name'] ?? '-';
                          final email = u['email'] ?? '-';
                          final active = (u['active'] ?? 1) == 1;
                          final isAdmin = (u['isAdmin'] ?? 0) == 1;
                          final hash = u['password'] ?? '';

                          return Card(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: active ? Colors.green : Colors.grey,
                                child: Text(name[0].toUpperCase()),
                              ),
                              title: Row(
                                children: [
                                  Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.bold))),
                                  if (isAdmin)
                                    const Chip(
                                      label: Text("Admin"),
                                      backgroundColor: Colors.orangeAccent,
                                      labelStyle: TextStyle(color: Colors.white),
                                    ),
                                ],
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(email),
                                  const SizedBox(height: 4),
                                  Text(
                                    active ? "Aktif" : "Nonaktif",
                                    style: TextStyle(
                                      color: active ? Colors.green : Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text("Hash: ${hash.substring(0, 10)}..."),
                                ],
                              ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (v) async {
                                  if (v == 'toggle') {
                                    await _toggleActive(id, active);
                                  } else if (v == 'reset') {
                                    await _resetPassword(id, email);
                                  } else if (v == 'copy') {
                                    await Clipboard.setData(ClipboardData(text: hash));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text("Hash disalin")),
                                    );
                                  } else if (v == 'delete') {
                                    await _deleteUser(id, email);
                                  } else if (v == 'admin') {
                                    await _toggleAdmin(id, isAdmin);
                                  }
                                },
                                itemBuilder: (_) => [
                                  PopupMenuItem(value: 'toggle', child: Text(active ? "Nonaktifkan" : "Aktifkan")),
                                  const PopupMenuItem(value: 'reset', child: Text("Reset Password")),
                                  const PopupMenuItem(value: 'copy', child: Text("Copy Hash")),
                                  PopupMenuItem(value: 'admin', child: Text(isAdmin ? "Cabut Admin" : "Jadikan Admin")),
                                  const PopupMenuItem(value: 'delete', child: Text("Hapus")),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
