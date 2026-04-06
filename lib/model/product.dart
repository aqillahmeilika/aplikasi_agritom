class Product {
  final int id;             // INTEGER dari database
  final String name;
  final String image;
  final double price;
  final String? description;
  final double? rating;
  final bool onSale;
  final int stock;
  final String? category;

  const Product({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    this.description,
    this.rating,
    this.onSale = false,
    this.stock = 0,
    this.category,
  });

  // =========================================================
  // 🔄 KONVERSI KE MAP (INSERT/UPDATE)
  // =========================================================
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'price': price,
      'description': description,
      'rating': rating,
      'onSale': onSale ? 1 : 0,
      'stock': stock,
      'category': category,
    };
  }

  // =========================================================
  // 🔄 KONVERSI DARI MAP (READ)
  // =========================================================
  factory Product.fromMap(Map<String, dynamic> map) {
    double _toDouble(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v.toDouble();
      if (v is double) return v;
      return double.tryParse(v.toString()) ?? 0;
    }

    int _toInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is double) return v.toInt();
      return int.tryParse(v.toString()) ?? 0;
    }

    return Product(
      id: _toInt(map['id']),
      name: (map['name'] ?? '').toString(),
      image: (map['image'] ?? '').toString(),
      price: _toDouble(map['price']),
      description: map['description']?.toString(),
      rating: _toDouble(map['rating']),
      onSale: map['onSale'] == 1 || map['onSale'] == true,
      stock: _toInt(map['stock']),
      category: map['category']?.toString(),
    );
  }

  // =========================================================
  // ✏️ COPY DATA 
  // =========================================================
  Product copyWith({
    int? id,
    String? name,
    String? image,
    double? price,
    String? description,
    double? rating,
    bool? onSale,
    int? stock,
    String? category,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      image: image ?? this.image,
      price: price ?? this.price,
      description: description ?? this.description,
      rating: rating ?? this.rating,
      onSale: onSale ?? this.onSale,
      stock: stock ?? this.stock,
      category: category ?? this.category,
    );
  }

  // =========================================================
  // FUNGSI UNTUK MENAMBAH STOK
  // =========================================================
  Product addStock(int quantity) {
    if (quantity <= 0) return this; // Tidak melakukan perubahan jika quantity <= 0

    return this.copyWith(stock: this.stock + quantity); // Update stok
  }
}
