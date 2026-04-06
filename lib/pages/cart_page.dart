// lib/pages/cart_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/cart.dart';
import '../widgets/qty_control.dart';
import '../theme.dart';
import '../services/product_service.dart';
import '../model/product.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  String rupiah(double n) => 'Rp ${n.toInt().toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]}.',
      )}';

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartModel>();

    return Scaffold(
      backgroundColor: AppTheme.red,
      appBar: AppBar(
        backgroundColor: AppTheme.red,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        centerTitle: true,
        title: Image.asset('assets/images/logo_farmer.png', height: 56),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Keranjang Saya", style: AppTheme.title(24)),
              const SizedBox(height: 12),

              Expanded(
                child: cart.items.isEmpty
                    ? const Center(
                        child: Text(
                          "Keranjang masih kosong",
                          style: TextStyle(color: Colors.white70),
                        ),
                      )
                    : ListView.separated(
                        itemCount: cart.items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) {
                          final e = cart.items[i];

                          // ambil stok realtime dari database
                          return FutureBuilder<Product?>(
                            future: ProductService().getById(e.product.id),
                            builder: (context, snap) {
                              final int stock = snap.data?.stock ?? 0;
                              final bool habis = stock <= 0;

                              return Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.asset(
                                        e.product.image,
                                        width: 64,
                                        height: 64,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    const SizedBox(width: 12),

                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            e.product.name,
                                            style: AppTheme.body(14, FontWeight.w700),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            rupiah(e.product.price),
                                            style: AppTheme.body(14, FontWeight.w700),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            habis ? "Stok: Habis" : "Stok: $stock",
                                            style: AppTheme.body(12, FontWeight.w500),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // kontrol qty
                                    QtyControl(
                                      qty: e.qty,
                                      max: stock,
                                      onAdd: () {
                                        if (e.qty < stock) {
                                          context.read<CartModel>().add(e.product);
                                        }
                                      },
                                      onMinus: () {
                                        context.read<CartModel>().add(e.product, inc: -1);
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),

              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Total", style: AppTheme.body(16, FontWeight.w700)),
                  Text(
                    rupiah(cart.total),
                    style: AppTheme.body(16, FontWeight.w700),
                  ),
                ],
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: cart.items.isEmpty
                  ? null
                  : () => Navigator.pushNamed(context, '/confirm'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD1D1D1),
                foregroundColor: Colors.black,
                minimumSize: const Size.fromHeight(60),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                "Checkout",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
