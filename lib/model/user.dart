// lib/model/user.dart
class User {
  final int? id;
  final String name;
  final String email;
  final String password; // menyimpan hashed password
  final String? address; // ✅ Tambahan kolom alamat pengguna
  final bool isAdmin; // ✅ Untuk menandai apakah user admin
  final bool active; // ✅ Untuk status aktif/nonaktif

  User({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    this.address,
    this.isAdmin = false,
    this.active = true,
  });

  // ===========================
  // Convert ke Map (untuk DB)
  // ===========================
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'password': password,
      'address': address ?? '',
      'isAdmin': isAdmin ? 1 : 0,
      'active': active ? 1 : 0,
    };
  }

  // ===========================
  // Convert dari Map (DB → Object)
  // ===========================
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      address: map['address'], // ✅ Ambil alamat user
      isAdmin: (map['isAdmin'] ?? 0) == 1,
      active: (map['active'] ?? 1) == 1,
    );
  }
}
