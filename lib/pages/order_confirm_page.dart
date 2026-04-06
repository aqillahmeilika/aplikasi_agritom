import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme.dart';
import '../model/cart.dart';
import '../widgets/qty_control.dart';
import '../services/order_service.dart';
import '../model/order.dart';
import '../services/product_service.dart';
import '../model/product.dart';

enum DeliveryType { delivery, pickup }
enum PaymentMethod { shopeepay, dana, gopay, ovo }

class OrderConfirmPage extends StatefulWidget {
  const OrderConfirmPage({super.key});

  @override
  State<OrderConfirmPage> createState() => _OrderConfirmPageState();
}

class _OrderConfirmPageState extends State<OrderConfirmPage> {
  final addressCtrl = TextEditingController(text: 'Jalan Site Kost Rizky');
  final phoneCtrl = TextEditingController(text: '0852-743-****');
  final emailCtrl = TextEditingController(text: 'aqillahmeilika15@gmail.com');

  DeliveryType? deliveryType;
  String? deliveryMethod;
  PaymentMethod? payment;

  bool _isProcessing = false;

  String rp(num n) => 'Rp ${n.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]}.',
      )}';

  @override
  void dispose() {
    addressCtrl.dispose();
    phoneCtrl.dispose();
    emailCtrl.dispose();
    super.dispose();
  }

  bool _isOrderValid(CartModel cart) {
    if (cart.items.isEmpty) return false;
    if (deliveryType == null) return false;
    if (payment == null) return false;

    if (deliveryType == DeliveryType.delivery && deliveryMethod == null) {
      return false;
    }
    return true;
  }

  void _showIncompleteWarning() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Harap lengkapi semua pilihan pengiriman dan pembayaran.'),
      ),
    );
  }

  Future<void> _editContactDialog() async {
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Ubah data penerima'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: addressCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Alamat lengkap'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Nomor HP'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Simpan')),
        ],
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartModel>();
    final isValid = _isOrderValid(cart);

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
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('KONFIRMASI PESANAN', style: AppTheme.title(22)),
            const SizedBox(height: 12),

            if (cart.items.isEmpty)
              const _EmptyCart()
            else
              ...cart.items.map(
                (e) => FutureBuilder<Product?>(
                  future: ProductService().getByName(e.product.name),
                  builder: (context, snap) {
                    final stock = snap.data?.stock ?? 0;
                    return _ItemRow(
                      image: e.product.image,
                      title: e.product.name,
                      priceText: rp(e.product.price),
                      qty: e.qty,
                      stock: stock,
                      onAdd: () => context.read<CartModel>().add(e.product),
                      onMinus: () => context.read<CartModel>().add(e.product, inc: -1),
                    );
                  },
                ),
              ),

            const Divider(height: 24, thickness: 1),

            Row(
              children: [
                Expanded(child: Text('Data penerima', style: AppTheme.body(14, FontWeight.w700))),
                TextButton(onPressed: _editContactDialog, child: const Text('Edit')),
              ],
            ),
            InfoRow(icon: Icons.location_on_outlined, text: addressCtrl.text),
            InfoRow(icon: Icons.phone_iphone_outlined, text: phoneCtrl.text),
            InfoRow(icon: Icons.alternate_email_outlined, text: emailCtrl.text),

            const Divider(height: 24, thickness: 1),

            Text('About Order', style: AppTheme.body(14, FontWeight.w700)),
            RadioListTile<DeliveryType>(
              value: DeliveryType.delivery,
              groupValue: deliveryType,
              title: const Text('Delivery'),
              onChanged: (v) {
                setState(() {
                  deliveryType = v;
                  deliveryMethod = 'Reguler (2–3 hari)';
                });
              },
            ),

            RadioListTile<DeliveryType>(
              value: DeliveryType.pickup,
              groupValue: deliveryType,
              title: const Text('Pick up'),
              onChanged: (v) {
                setState(() {
                  deliveryType = v;
                  deliveryMethod = null;
                });
              },
            ),

            if (deliveryType == DeliveryType.delivery)
              _DropdownRow(
                leading: Icons.local_shipping_outlined,
                title: 'Metode pengiriman',
                value: deliveryMethod!,
                items: const ['Reguler (2–3 hari)', 'Kilat (1–2 hari)', 'Same Day'],
                onChanged: (v) => setState(() => deliveryMethod = v),
              ),

            const Divider(height: 24, thickness: 1),

            Text('Pembayaran', style: AppTheme.body(14, FontWeight.w700)),
            _paymentTile(PaymentMethod.shopeepay, 'ShopeePay'),
            _paymentTile(PaymentMethod.dana, 'DANA'),
            _paymentTile(PaymentMethod.gopay, 'GoPay'),
            _paymentTile(PaymentMethod.ovo, 'OVO'),

            const Divider(height: 24, thickness: 1),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('TOTAL', style: AppTheme.body(16, FontWeight.w700)),
                Text(rp(cart.total), style: AppTheme.body(16, FontWeight.w700)),
              ],
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: (!isValid || _isProcessing)
                  ? null
                  : () async {
                      if (!isValid) {
                        _showIncompleteWarning();
                        return;
                      }

                      setState(() => _isProcessing = true);

                      final prefs = await SharedPreferences.getInstance();
                      final userId = prefs.getInt('user_id') ?? 0;

                      // 🔥 MULTI PRODUK FORMAT FIX → name|qty,name|qty
                      final newOrder = Order(
                        userId: userId,
                        productName: cart.items
                            .map((e) => '${e.product.name}|${e.qty}')
                            .join(','),
                        quantity: cart.items.fold(0, (sum, e) => sum + e.qty),
                        total: cart.total.toDouble(),
                        paymentMethod: payment.toString().split('.').last,
                        address: addressCtrl.text,
                      );

                      showDialog(
                        barrierDismissible: false,
                        context: context,
                        builder: (_) => const Center(child: CircularProgressIndicator()),
                      );

                      try {
                        final orderId = await OrderService().createOrder(newOrder);

                        Navigator.of(context, rootNavigator: true).pop();

                        if (orderId > 0) {
                          Navigator.pushNamed(
                            context,
                            '/order-status',
                            arguments: orderId,
                          );
                          cart.clear();
                        }
                      } catch (e) {
                        Navigator.of(context, rootNavigator: true).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Terjadi kesalahan: $e')),
                        );
                      } finally {
                        setState(() => _isProcessing = false);
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    (isValid && !_isProcessing) ? Colors.black : const Color(0xFFD1D1D1),
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(_isProcessing ? 'Memproses...' : 'Konfirmasi pemesanan'),
            ),
          ],
        ),
      ),
    );
  }

  RadioListTile<PaymentMethod> _paymentTile(PaymentMethod method, String title) {
    return RadioListTile(
      value: method,
      groupValue: payment,
      title: Text(title),
      onChanged: (v) => setState(() => payment = v),
    );
  }
}

/////////////////////////////
// Widgets
/////////////////////////////

class InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const InfoRow({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.black87),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.black))),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final String image;
  final String title;
  final String priceText;
  final int qty;
  final int stock;
  final VoidCallback onAdd;
  final VoidCallback onMinus;

  const _ItemRow({
    required this.image,
    required this.title,
    required this.priceText,
    required this.qty,
    required this.stock,
    required this.onAdd,
    required this.onMinus,
  });

  @override
  Widget build(BuildContext context) {
    final outOfStock = stock <= 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(image, width: 64, height: 64, fit: BoxFit.cover),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.body(14, FontWeight.w700)),
                Text(priceText, style: AppTheme.body(14, FontWeight.w700)),
                const SizedBox(height: 4),
                Text(outOfStock ? 'Stok: Habis' : 'Stok: $stock',
                    style: AppTheme.body(12, FontWeight.w500)),
              ],
            ),
          ),
          QtyControl(qty: qty, max: stock, onAdd: onAdd, onMinus: onMinus),
        ],
      ),
    );
  }
}

class _DropdownRow extends StatelessWidget {
  final IconData leading;
  final String title;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _DropdownRow({
    required this.leading,
    required this.title,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(leading, color: Colors.black87),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: const TextStyle(color: Colors.black))),
          DropdownButton<String>(
            value: value,
            underline: const SizedBox.shrink(),
            dropdownColor: Colors.white,
            items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 80,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Keranjang masih kosong',
          style: TextStyle(color: Colors.white70),
        ),
      ),
    );
  }
}
