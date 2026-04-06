// lib/model/order.dart
class Order {
  final int? id;
  final int? userId;               // ✅ Tambahan: ID user
  final String productName;
  final int quantity;
  final double total;              // wajib dan non-nullable
  final String paymentMethod;
  final String? address;           // ✅ Tambahan: alamat pengiriman

  Order({
    this.id,
    this.userId,                   // ✅ Tambahan
    required this.productName,
    required this.quantity,
    required this.total,
    required this.paymentMethod,
    this.address,                  // ✅ Tambahan
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,             // ✅ disimpan ke DB
      'productName': productName,
      'quantity': quantity,
      'total': total,
      'paymentMethod': paymentMethod,
      'address': address,           // ✅ disimpan ke DB
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    int parseInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      return int.tryParse(v.toString()) ?? 0;
    }

    double parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is double) return v;
      if (v is int) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    return Order(
      id: map['id'] as int?,
      userId: parseInt(map['userId']),                     // ✅ dibaca dari DB
      productName: (map['productName'] ?? '').toString(),
      quantity: parseInt(map['quantity']),
      total: parseDouble(map['total']),
      paymentMethod: (map['paymentMethod'] ?? '').toString(),
      address: (map['address'] ?? '').toString(),           // ✅ dibaca dari DB
    );
  }
}
