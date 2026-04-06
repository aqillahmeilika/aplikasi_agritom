import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../db/db_helper.dart';
import '../model/user.dart';

class AuthService {
  final DbHelper _db = DbHelper();

  // ======================================================
  // 🔐 HASH PASSWORD
  // ======================================================
  static String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // ======================================================
  // 🛠️ FIX SESSION JIKA USER SUDAH TIDAK ADA DI DATABASE
  // ======================================================
  Future<void> fixInvalidSession() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id') ?? 0;

    if (userId == 0) return; // tidak ada sesi

    final user = await _db.getUserById(userId);

    if (user == null) {
      await prefs.clear();
      print("⚠️ Session direset karena user sudah tidak ada di database.");
    }
  }

  // ======================================================
  // 👤 REGISTER USER BARU
  // ======================================================
  Future<int> registerUser(
    String name,
    String email,
    String password, {
    String? address,
    bool isAdmin = false,
  }) async {
    try {
      final existing = await _db.getUserByEmail(email);
      if (existing != null) return -2; // Email sudah digunakan

      final id = await _db.insertUser({
        'name': name,
        'email': email,
        'password': hashPassword(password),
        'address': address ?? '',
        'active': 1,
        'isAdmin': isAdmin ? 1 : 0,
      });
      return id;
    } catch (e, st) {
      print('❌ registerUser error: $e\n$st');
      return -1;
    }
  }

  Future<int> register(User user, {bool isAdmin = false}) {
    return registerUser(
      user.name,
      user.email,
      user.password,
      address: user.address,
      isAdmin: isAdmin,
    );
  }

  // ======================================================
  // 🔑 LOGIN DAN SIMPAN SESI
  // ======================================================
  Future<User?> login(String email, String password) async {
    try {
      final row = await _db.getUserByEmail(email);
      if (row == null) return null;

      final bool active = (row['active'] ?? 1) == 1;
      if (!active) return null;

      final storedHash = (row['password'] as String?) ?? '';
      if (storedHash != hashPassword(password)) return null;

      // Simpan sesi
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('user_id', row['id'] as int);
      await prefs.setString('user_name', (row['name'] as String?) ?? '');
      await prefs.setString('user_email', (row['email'] as String?) ?? '');
      await prefs.setString('user_address', (row['address'] as String?) ?? '');
      await prefs.setBool('is_admin', ((row['isAdmin'] ?? 0) == 1));
      await prefs.setBool('is_active', active);
      await prefs.setBool('is_logged_in', true);

      print('✅ LOGIN SUCCESS for ${row['email']} (id=${row['id']})');
      return User.fromMap(row);
    } catch (e, st) {
      print('❌ Error login: $e\n$st');
      return null;
    }
  }

  // ======================================================
  // 🚪 LOGOUT
  // ======================================================
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    print('✅ User logout, session cleared.');
  }

  // ======================================================
  // 📱 STATUS LOGIN & ROLE
  // ======================================================
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('is_logged_in') ?? false;
  }

  Future<bool> isAdmin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('is_admin') ?? false;
  }

  // ======================================================
  // 🧾 SESSION SAAT INI
  // ======================================================
  Future<Map<String, dynamic>> currentSession() async {
    final p = await SharedPreferences.getInstance();
    final session = {
      'user_id': p.getInt('user_id'),
      'user_name': p.getString('user_name'),
      'user_email': p.getString('user_email'),
      'user_address': p.getString('user_address'),
      'is_admin': p.getBool('is_admin') ?? false,
      'is_active': p.getBool('is_active') ?? true,
      'is_logged_in': p.getBool('is_logged_in') ?? false,
    };
    print('🔎 Current session: $session');
    return session;
  }

  // ======================================================
  // 👤 GET CURRENT USER
  // ======================================================
  Future<Map<String, dynamic>?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getInt('user_id');
      if (id == null) return null;

      final user = await _db.getUserById(id);
      return user;
    } catch (e, st) {
      print('❌ getCurrentUser error: $e\n$st');
      return null;
    }
  }

  Future<int> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id') ?? 0;
  }

  // ======================================================
  // 👥 MANAJEMEN USER
  // ======================================================
  Future<bool> isEmailExists(String email) async {
    final row = await _db.getUserByEmail(email);
    return row != null;
  }

  Future<List<User>> getAllUsers() async {
    final res = await _db.getAllUsers();
    return res.map((e) => User.fromMap(e)).toList();
  }

  // ======================================================
  // 🔄 RESET & GANTI PASSWORD
  // ======================================================
  Future<bool> resetPasswordById(int userId, String newPassword) async {
    try {
      final rows =
          await _db.updateUserPassword(userId, hashPassword(newPassword));
      return rows > 0;
    } catch (e, st) {
      print('❌ resetPasswordById error: $e\n$st');
      return false;
    }
  }

  Future<bool> changePassword(
      int userId, String oldPassword, String newPassword) async {
    try {
      final row = await _db.getUserById(userId);
      if (row == null) return false;
      if ((row['password'] as String? ?? '') != hashPassword(oldPassword))
        return false;
      final rows =
          await _db.updateUserPassword(userId, hashPassword(newPassword));
      return rows > 0;
    } catch (e, st) {
      print('❌ changePassword error: $e\n$st');
      return false;
    }
  }

  // ======================================================
  // 🧩 AKTIFKAN / NONAKTIFKAN USER
  // ======================================================
  Future<bool> setUserActive(int userId, bool active) async {
    try {
      final rows = await _db.updateUserActive(userId, active);
      return rows > 0;
    } catch (e, st) {
      print('❌ setUserActive error: $e\n$st');
      return false;
    }
  }

  // ======================================================
  // 🧑‍💼 SET ADMIN
  // ======================================================
  Future<bool> setUserAdmin(int userId, bool isAdmin) async {
    try {
      final db = await _db.database;
      final rows = await db.update(
        'users',
        {'isAdmin': isAdmin ? 1 : 0},
        where: 'id = ?',
        whereArgs: [userId],
      );
      print('✅ setUserAdmin: id=$userId -> isAdmin=$isAdmin');
      return rows > 0;
    } catch (e, st) {
      print('❌ setUserAdmin error: $e\n$st');
      return false;
    }
  }

  // ======================================================
  // 🗑️ HAPUS USER
  // ======================================================
  Future<bool> deleteUserById(int userId) async {
    try {
      final rows = await _db.deleteUserById(userId);
      return rows > 0;
    } catch (e, st) {
      print('❌ deleteUserById error: $e\n$st');
      return false;
    }
  }

  // ======================================================
  // 🧠 UPDATE PROFIL
  // ======================================================
  Future<bool> updateProfile(
    int userId,
    String name,
    String email,
    String address,
  ) async {
    try {
      final rows = await _db.updateUserProfile(userId, name, email, address);
      if (rows > 0) {
        final prefs = await SharedPreferences.getInstance();
        if (prefs.getInt('user_id') == userId) {
          await prefs.setString('user_name', name);
          await prefs.setString('user_email', email);
          await prefs.setString('user_address', address);
        }
        return true;
      }
      return false;
    } catch (e, st) {
      print('❌ updateProfile error: $e\n$st');
      return false;
    }
  }
}
