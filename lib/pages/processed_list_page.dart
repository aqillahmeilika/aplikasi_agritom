import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../model/product.dart';
import '../model/cart.dart';
import '../db/db_helper.dart';
import '../model/product_notifier.dart'; // ✅ Import Notifier

class ProcessedListPage extends StatefulWidget {
  const ProcessedListPage({super.key});

  @override
  State<ProcessedListPage> createState() => _ProcessedListPageState();
}

class _ProcessedListPageState extends State<ProcessedListPage> {
  List<Product> products = [];
  bool loading = true;

  // ID produk = integer
  final Set<int> selectedIds = {};

  String rp(num n) => 'Rp ${n.toInt().toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]}.',
  )}';

  @override
  void initState() {
    super.initState();
    _loadProcessedProducts();
  }

  // ✅ PENTING: Tambahkan listener di didChangeDependencies
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Listener ke ProductNotifier
    // Ini akan memicu pemuatan ulang data jika Admin melakukan perubahan
    final notifier = context.watch<ProductNotifier>();
    _loadProcessedProducts();
  }

  Future<void> _loadProcessedProducts() async {
    setState(() => loading = true);

    final db = DbHelper();

    // Ambil produk yang stok > 0
    final raw = await db.getAvailableProducts();

    setState(() {
      products = raw
          .map((e) => Product.fromMap(e))
          .where((p) => p.category == "Olahan Tomat") // FILTER PRODUK OLAHAN
          .toList();

      loading = false;
    });
  }

  // Fungsi untuk menambah stok sesuai input pengguna
  void _updateStock(Product product) {
    showDialog<int>(
      context: context,
      builder: (context) {
        int? quantityToAdd;
        return AlertDialog(
          title: Text('Tambah Stok untuk ${product.name}'),
          content: TextField(
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Jumlah Stok',
              hintText: 'Masukkan jumlah stok yang ingin ditambahkan',
            ),
            onChanged: (value) {
              quantityToAdd = int.tryParse(value); // Mengubah input ke integer
            },
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                if (quantityToAdd != null && quantityToAdd! > 0) {
                  setState(() {
                    // Update stok produk
                    product = product.copyWith(stock: product.stock + quantityToAdd!);
                  });

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${quantityToAdd!} stok ditambahkan ke ${product.name}')),
                  );
                  Navigator.of(context).pop();
                } else {
                  // Tampilkan error jika input invalid
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Jumlah stok tidak valid")),
                  );
                }
              },
              child: const Text('Tambahkan'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
          ],
        );
      },
    );
  }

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
        title: Image.asset('assets/images/logo_farmer.png', height: 72),
      ),

      // BODY
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : products.isEmpty
              ? const Center(
                  child: Text(
                    "Belum ada produk olahan tomat",
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: products.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.78,
                  ),
                  itemBuilder: (_, i) {
                    final p = products[i];
                    final selected = selectedIds.contains(p.id);

                    return _SelectableCard(
                      product: p,
                      priceText: rp(p.price),
                      selected: selected,
                      onTap: () {
                        setState(() {
                          selected
                              ? selectedIds.remove(p.id)
                              : selectedIds.add(p.id);
                        });
                      },
                      onOpenDetail: () {
                        Navigator.pushNamed(
                          context,
                          '/detail',
                          arguments: p,
                        );
                      },
                    );
                  },
                ),

      // TOMBOL KERANJANG
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/cart'),
        label: Text('Keranjang (${cart.count})'),
        icon: const Icon(Icons.shopping_cart_outlined),
      ),

      // BUTTON TAMBAH KE KERANJANG
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD1D1D1),
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: _addSelectedToCart,
            child: const Text(
              'Tambahkan keranjang',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }

  // Tambah ke keranjang
  void _addSelectedToCart() {
    if (selectedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pilih produk terlebih dahulu")),
      );
      return;
    }

    final cartModel = context.read<CartModel>();

    final selectedProducts = products.where((p) => selectedIds.contains(p.id));

    for (final p in selectedProducts) {
      cartModel.add(p);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${selectedIds.length} produk ditambahkan ke keranjang"),
      ),
    );

    selectedIds.clear();
    setState(() {});

    Navigator.pushNamed(context, '/cart');
  }
}

// ===============================
//   KARTU PRODUK
// ===============================
class _SelectableCard extends StatelessWidget {
  final Product product;
  final String priceText;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onOpenDetail;

  const _SelectableCard({
    required this.product,
    required this.priceText,
    required this.selected,
    required this.onTap,
    required this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      onTap: onOpenDetail,
                      child: Image.asset(
                        product.image,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.image_not_supported, size: 48, color: Colors.black54),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  product.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green[300],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    priceText,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),

          // ICON SELECTED
          if (selected)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.check_circle,
                        color: Colors.green, size: 28),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
