import 'package:flutter/material.dart';
import '../model/product.dart';
import '../theme.dart';

class ProductTile extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductTile({
    super.key,
    required this.product,
    required this.onTap,
  });

  // FIX ❗ terima double, konversi ke int
  String rupiah(double n) => 'Rp ${n.toInt().toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]}.',
      )}';

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: product.image.isEmpty
                  ? Container(color: Colors.white24)
                  : Image.asset(
                      product.image,
                      fit: BoxFit.cover,
                    ),
            ),
          ),

          const SizedBox(height: 8),

          // Nama produk
          Text(
            product.name,
            style: AppTheme.body(12, FontWeight.w700),
          ),

          const SizedBox(height: 6),

          // Harga
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.chip,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              rupiah(product.price),   // FIXED
              style: AppTheme.body(13, FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
