// lib/pages/payment_success_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme.dart';
import '../model/cart.dart';

class PaymentSuccessPage extends StatefulWidget {
  const PaymentSuccessPage({super.key});

  @override
  State<PaymentSuccessPage> createState() => _PaymentSuccessPageState();
}

class _PaymentSuccessPageState extends State<PaymentSuccessPage> {
  String? orderIdStr;
  Map<String, dynamic>? rawArgs; // jika kamu kirim map (mis. ada 'updates')
  int? _orderIdInt; // versi int untuk navigasi

  @override
  void initState() {
    super.initState();
    // kosongkan keranjang ketika masuk halaman sukses
    Future.microtask(() => context.read<CartModel>().clear());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Ambil argumen yang dikirim melalui Navigator.pushNamed(..., arguments: ...)
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is int) {
      _orderIdInt = args;
      orderIdStr = args.toString();
      rawArgs = {'orderId': args};
    } else if (args is String) {
      orderIdStr = args;
      rawArgs = {'orderId': args};
      _orderIdInt = int.tryParse(args);
    } else if (args is Map) {
      // Jika map dengan dynamic values
      rawArgs = Map<String, dynamic>.from(args);
      final dynamic v = rawArgs!['orderId'];
      if (v is int) {
        _orderIdInt = v;
        orderIdStr = v.toString();
      } else if (v is String) {
        orderIdStr = v;
        _orderIdInt = int.tryParse(v);
      } else if (v is num) {
        _orderIdInt = v.toInt();
        orderIdStr = _orderIdInt.toString();
      }
    }

    // Debug prints untuk memastikan argumen terima
    // Hapus atau komentari baris print ini setelah debug selesai
    // ignore: avoid_print
    print('DEBUG PaymentSuccessPage.didChangeDependencies args=$args, parsed orderId=$_orderIdInt');

    // Simpan orderId ke SharedPreferences sebagai fallback (jika tersedia)
    if (_orderIdInt != null) {
      _saveOrderIdToPrefs(_orderIdInt!);
    } else if (orderIdStr != null) {
      // coba parse dan simpan jika bisa
      final parsed = int.tryParse(orderIdStr!);
      if (parsed != null) {
        _orderIdInt = parsed;
        _saveOrderIdToPrefs(parsed);
      }
    }

    // trigger rebuild agar nomor pesanan tampil
    if (mounted) setState(() {});
  }

  Future<void> _saveOrderIdToPrefs(int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('order_id', id.toString());
      // ignore: avoid_print
      print('DEBUG saved order_id to prefs: $id');
    } catch (e) {
      // ignore atau log jika perlu
      // ignore: avoid_print
      print('Failed to save order id: $e');
    }
  }

  void _goToOrderStatus() async {
    // Pastikan kita punya int orderId
    int? id = _orderIdInt;

    // Jika belum ada, coba ambil dari rawArgs
    if (id == null && rawArgs != null) {
      final dynamic v = rawArgs!['orderId'];
      if (v is int) id = v;
      else if (v is String) id = int.tryParse(v);
      else if (v is num) id = v.toInt();
    }

    // Jika masih null, coba dari string orderIdStr
    if (id == null && orderIdStr != null) {
      id = int.tryParse(orderIdStr!);
    }

    // Jika tetap null, beri pesan
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nomor pesanan tidak ditemukan.')),
      );
      return;
    }

    // Simpan kembali ke prefs (pastikan ada) dan tunggu selesai
    await _saveOrderIdToPrefs(id);

    // Kirim id (int) ke halaman order status sebagai argument (map supaya fleksibel)
    final Map<String, dynamic> arguments = {'orderId': id};

    // Debug print
    // ignore: avoid_print
    print('DEBUG Navigating to /order-status with arguments: $arguments');

    // Navigasi: hapus history dan buka halaman status
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/order-status',
      (route) => false,
      arguments: arguments,
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      // cegah back ke halaman sebelumnya
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: AppTheme.red,
        appBar: AppBar(
          backgroundColor: AppTheme.red,
          elevation: 0,
          automaticallyImplyLeading: false,
          centerTitle: true,
          title: Image.asset('assets/images/logo_farmer.png', height: 56),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            children: [
              const SizedBox(height: 24),
              Align(
                child: Image.asset(
                  'assets/images/check_badge.png',
                  height: 130,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.check_circle, size: 120, color: Colors.green),
                ),
              ),
              const SizedBox(height: 24),
              Center(child: Text('PESANAN BERHASIL', style: AppTheme.title(22))),
              const SizedBox(height: 8),
              if (orderIdStr != null)
                Center(
                  child: Text('Nomor pesanan: $orderIdStr',
                      style: AppTheme.body(13, FontWeight.w700)),
                ),
              const SizedBox(height: 8),
              const Center(
                child: Text(
                  'Silahkan tunggu pesanan anda',
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 28),

              // tombol: Lihat status pesanan
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _orderIdInt == null ? null : _goToOrderStatus,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _orderIdInt == null ? Colors.grey.shade300 : const Color(0xFFD1D1D1),
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  child: const Text('Lihat status pesanan'),
                ),
              ),
              const SizedBox(height: 12),

              // tombol: Kembali ke beranda
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                      context, '/category', (route) => false),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.black54),
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  child: const Text('Kembali ke beranda'),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
