import 'package:flutter/foundation.dart';
import 'product.dart';

class CartItem {
  final Product product;
  int qty;

  CartItem({required this.product, this.qty = 1});

  double get subtotal => product.price * qty;
}

class CartModel extends ChangeNotifier {
  // ❗ key harus int karena Product.id = int
  final Map<int, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();

  double get total => _items.values.fold(0, (sum, it) => sum + it.subtotal);

  int get count => _items.length;

  int get totalItems => _items.values.fold(0, (sum, it) => sum + it.qty);

  int qtyOf(int productId) => _items[productId]?.qty ?? 0;

  // =======================================================
  // ADD PRODUK
  // =======================================================
  void add(Product p, {int inc = 1, int? max}) {
    final id = p.id;

    _items.putIfAbsent(id, () => CartItem(product: p, qty: 0));

    final current = _items[id]!.qty;
    final next = current + inc;

    final capped = max == null
        ? next
        : next.clamp(0, max) as int;

    if (capped <= 0) {
      _items.remove(id);
    } else {
      _items[id]!.qty = capped;
      _items[id] = CartItem(product: p, qty: capped);
    }

    notifyListeners();
  }

  // =======================================================
  // SET QTY LANGSUNG
  // =======================================================
  void setQty(Product p, int newQty, {int? max}) {
    final clamped = max == null ? newQty : newQty.clamp(0, max) as int;

    if (clamped <= 0) {
      _items.remove(p.id);
    } else {
      _items[p.id] = CartItem(product: p, qty: clamped);
    }

    notifyListeners();
  }

  // =======================================================
  // HAPUS ITEM
  // =======================================================
  void remove(Product p) {
    _items.remove(p.id);
    notifyListeners();
  }

  // =======================================================
  // KOSONGKAN SEMUA
  // =======================================================
  void clear() {
    _items.clear();
    notifyListeners();
  }
}
