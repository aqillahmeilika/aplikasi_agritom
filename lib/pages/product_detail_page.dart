// lib/pages/product_detail_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/product.dart';
import '../model/cart.dart';
import '../theme.dart';
import '../widgets/qty_control.dart';
import '../services/product_service.dart';

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({super.key});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final _productService = ProductService();
  int _qty = 1;

  // Format harga
  String rp(double n) => 'Rp ${n.toInt().toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]}.',
      )}';

  Future<Product?> _fetchFreshBy(Product base) async {
    if (base.id is int) {
      return _productService.getById(base.id);
    }
    return null;
  }

  void _addQtyTimes(CartModel cart, Product p, int times) {
    for (var i = 0; i < times; i++) {
      cart.add(p);
    }
  }

  @override
  Widget build(BuildContext context) {
    final navProduct = ModalRoute.of(context)!.settings.arguments as Product;
    final cart = context.watch<CartModel>();

    return FutureBuilder<Product?>(
      future: _fetchFreshBy(navProduct),
      builder: (context, snap) {
        final Product p = snap.data ?? navProduct;
        final int stock = p.stock;
        final bool outOfStock = stock <= 0;

        _qty = _qty.clamp(1, outOfStock ? 1 : stock);

        return Scaffold(
          backgroundColor: AppTheme.red,
          appBar: AppBar(
            backgroundColor: AppTheme.red,
            elevation: 0,
            leading: const BackButton(color: Colors.white),
            centerTitle: true,
            title: Image.asset('assets/images/logo_farmer.png', height: 56),
          ),

          body: SafeArea(
            child: snap.connectionState == ConnectionState.waiting &&
                    snap.data == null
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white))
                : ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      Text(
                        'DETAIL PRODUK',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),

                      // Gambar produk
                      Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            p.image,
                            height: 240,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      Text(
                        p.description ??
                            'Produk olahan dari tomat segar pilihan.',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 18,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),

                      // Harga
                      Text(
                        rp(p.price),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 14),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            outOfStock ? "Stok: Habis" : "Stok: $stock",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          if (!outOfStock) ...[
                            const SizedBox(width: 16),
                            QtyControl(
                              qty: _qty,
                              max: stock,
                              onAdd: () => setState(() => _qty++),
                              onMinus: () => setState(() => _qty--),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 40),

                      // Tombol Tambah ke Keranjang
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: outOfStock
                                ? Colors.grey.shade500
                                : Colors.white,
                            foregroundColor:
                                outOfStock ? Colors.black45 : AppTheme.red,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: outOfStock
                              ? null
                              : () {
                                  final allowed = _qty.clamp(1, stock);
                                  _addQtyTimes(cart, p, allowed);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      backgroundColor: Colors.white,
                                      content: Text(
                                        '${p.name} x$allowed ditambahkan ke keranjang',
                                        style: const TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                          child: Text(
                            outOfStock
                                ? 'Stok Habis'
                                : 'Tambahkan ke Keranjang',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),

          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: Colors.blueAccent,
            onPressed: () => Navigator.pushNamed(context, '/cart'),
            label: Text(
              'Keranjang (${cart.count})',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
          ),
        );
      },
    );
  }
}
