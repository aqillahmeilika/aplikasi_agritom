// lib/db/db_initializer.dart
import 'package:flutter/foundation.dart';
import 'db_helper.dart';
import '../services/auth_service.dart';

class Account {
  final String name;
  final String email;
  final String password; // plain text -> akan di-hash oleh AuthService

  Account({required this.name, required this.email, required this.password});
}

class DbInitializer {
  final DbHelper db = DbHelper();
  final AuthService _auth = AuthService();

  /// Fungsi ini akan mengisi data awal (produk tomat segar dan olahan)
  /// dan menambahkan akun user default jika belum ada user di tabel users.
  Future<void> seedData() async {
    // ---------- SEED PRODUK ----------
    try {
      final existingProducts = await db.getAllProducts();

      // Hanya isi data produk jika database masih kosong
      if (existingProducts.isEmpty) {
        if (kDebugMode) print('🌱 Menambahkan data awal produk AGRITOM...');

        // ---------- PRODUK TOMAT SEGAR ----------
        await db.insertProduct({
          'name': 'Tomat Cherry 250g',
          'image': 'assets/images/tomatcherry_farmer.png',
          'price': 25000.0,
          'category': 'Tomat Segar',
        });

        await db.insertProduct({
          'name': 'Tomat Plum/Roma 400g',
          'image': 'assets/images/tomatplum_farmer.png',
          'price': 23000.0,
          'category': 'Tomat Segar',
        });

        await db.insertProduct({
          'name': 'Tomat Hijau 250g',
          'image': 'assets/images/tomathijau_farmer.png',
          'price': 8000.0,
          'category': 'Tomat Segar',
        });

        await db.insertProduct({
          'name': 'Tomat Organik 250g',
          'image': 'assets/images/tomatorganik_farmer.png',
          'price': 30000.0,
          'category': 'Tomat Segar',
        });

        // ---------- PRODUK OLAHAN TOMAT ----------
        await db.insertProduct({
          'name': 'Saus Tomat 250ml',
          'image': 'assets/images/saustomat_farmer.png',
          'price': 18000.0,
          'category': 'Olahan Tomat',
        });

        await db.insertProduct({
          'name': 'Tomat Kupas 500ml',
          'image': 'assets/images/tomatkupas_farmer.png',
          'price': 35000.0,
          'category': 'Olahan Tomat',
        });

        await db.insertProduct({
          'name': 'Jus Tomat',
          'image': 'assets/images/justomat_farmer.png',
          'price': 8000.0,
          'category': 'Olahan Tomat',
        });

        await db.insertProduct({
          'name': 'Acar Tomat Hijau',
          'image': 'assets/images/acartomat_farmer.png',
          'price': 39000.0,
          'category': 'Olahan Tomat',
        });

        if (kDebugMode) print('✅ Data awal produk AGRITOM berhasil ditambahkan!');
      } else {
        if (kDebugMode) print('✅ Data produk sudah ada, tidak perlu di-seed ulang.');
      }
    } catch (e, st) {
      if (kDebugMode) print('ERROR seeding products: $e\n$st');
    }

    // ---------- SEED USERS ----------
    try {
      final users = await db.getAllUsers();
      if (users.isNotEmpty) {
        if (kDebugMode) print('✅ Users already exist (${users.length}), skipping user seed.');
        return;
      }

      if (kDebugMode) print('🌱 Menambahkan akun user default...');

      // Daftar akun default (ganti sesuai kebutuhan)
      final defaultAccounts = [
        Account(name: 'Admin', email: 'admin@agritom.local', password: 'admin123'),
        Account(name: 'User One', email: 'user1@agritom.local', password: 'user123'),
        Account(name: 'User Two', email: 'user2@agritom.local', password: 'user234'),
      ];

      final List<int> createdIds = <int>[];

      for (final a in defaultAccounts) {
        try {
          final dynamic rawRes = await _auth.registerUser(a.name, a.email, a.password);

          // Normalisasi hasil menjadi int? dengan aman
          int? resInt;
          if (rawRes is int) {
            resInt = rawRes;
          } else if (rawRes is String) {
            resInt = int.tryParse(rawRes);
          } else if (rawRes != null) {
            resInt = int.tryParse(rawRes.toString());
          }

          if (resInt != null && resInt > 0) {
            createdIds.add(resInt);
          } else {
            // bila -2 (email exists) atau -1 (error) atau null, log untuk debugging
            debugPrint('registerUser returned $resInt for ${a.email}');
          }
        } catch (e, st) {
          debugPrint('Exception registering ${a.email}: $e\n$st');
        }
      }

      if (kDebugMode) print('✅ Seeded users (ids): $createdIds');
    } catch (e, st) {
      if (kDebugMode) print('ERROR seeding users: $e\n$st');
    }
  }

  /// Utility: reset semua user lalu seed ulang (berguna utk development/testing)
  Future<List<int>> resetUsersAndSeed(List<Account> accounts) async {
    final List<int> created = <int>[];
    try {
      final dbInstance = await db.database;
      // Hapus semua user
      await dbInstance.delete('users');

      for (final a in accounts) {
        try {
          final dynamic rawRes = await _auth.registerUser(a.name, a.email, a.password);

          int? resInt;
          if (rawRes is int) {
            resInt = rawRes;
          } else if (rawRes is String) {
            resInt = int.tryParse(rawRes);
          } else if (rawRes != null) {
            resInt = int.tryParse(rawRes.toString());
          }

          if (resInt != null && resInt > 0) {
            created.add(resInt);
          } else {
            debugPrint('registerUser returned $resInt for ${a.email} during reset');
          }
        } catch (e, st) {
          debugPrint('Exception registering ${a.email} during reset: $e\n$st');
        }
      }

      if (kDebugMode) print('DEBUG resetUsersAndSeed created ${created.length} users -> $created');
      return created;
    } catch (e, st) {
      if (kDebugMode) print('ERROR resetUsersAndSeed: $e\n$st');
      return created;
    }
  }
}
