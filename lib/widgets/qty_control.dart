import 'package:flutter/material.dart';

class QtyControl extends StatelessWidget {
  /// Qty saat ini (dikontrol oleh parent)
  final int qty;

  /// Batas minimal (default 1)
  final int min;

  /// Batas maksimal = stok yang tersedia
  final int max;

  /// Callback saat + dan - ditekan (boleh null ketika disabled)
  final VoidCallback? onAdd;
  final VoidCallback? onMinus;

  const QtyControl({
    super.key,
    required this.qty,
    required this.max,
    this.min = 1,
    this.onAdd,
    this.onMinus,
  });

  @override
  Widget build(BuildContext context) {
    final bool outOfStock = max <= 0;
    final bool disableMinus = outOfStock || qty <= min;
    final bool disablePlus  = outOfStock || qty >= max;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: disableMinus ? null : onMinus,
          icon: const Icon(Icons.remove),
        ),
        Text(outOfStock ? '0' : '$qty'),
        IconButton(
          onPressed: disablePlus ? null : onAdd,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
