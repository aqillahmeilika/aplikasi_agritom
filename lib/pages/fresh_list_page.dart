import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../model/product.dart';
import '../model/cart.dart';
import '../db/db_helper.dart';

class FreshListPage extends StatefulWidget {
  final String category;

  const FreshListPage({super.key, required this.category});

  @override
  State<FreshListPage> createState() => _FreshListPageState();
}

class _FreshListPageState extends State<FreshListPage> {
  List<Product> products = [];
  List<Product> filteredProducts = [];
  bool loading = true;

  final Set<int> selectedIds = {};
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final data = await DbHelper().getAvailableProductsByCategory(widget.category);

    setState(() {
      products = data.map((e) => Product.fromMap(e)).toList();
      filteredProducts = products;
      loading = false;
    });
  }

  void _runFilter(String query) {
    query = query.toLowerCase();
    setState(() {
      filteredProducts = products.where((p) {
        return p.name.toLowerCase().contains(query);
      }).toList();
    });
  }

  String rp(num n) => 'Rp ${n.toString().replaceAllMapped(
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
        leading: const BackButton(color: Colors.white),
        centerTitle: true,
        title: Text(
          widget.category,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // ==========================
      // 🔍 SEARCH BAR
      // ==========================
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: TextField(
              controller: _searchCtrl,
              onChanged: _runFilter,
              style: const TextStyle(color: Colors.black, fontSize: 16),
              decoration: InputDecoration(
                hintText: "Cari produk...",
                hintStyle: const TextStyle(color: Colors.black54),
                prefixIcon: const Icon(Icons.search, color: Colors.black),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator(color: Colors.white))
                : filteredProducts.isEmpty
                    ? const Center(
                        child: Text(
                          'Tidak ada produk cocok.',
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredProducts.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.78,
                        ),
                        itemBuilder: (_, i) {
                          final p = filteredProducts[i];
                          final selected = selectedIds.contains(p.id);

                          return _SelectableCard(
                            product: p,
                            priceText: rp(p.price),
                            selected: selected,
                            onTap: () {
                              setState(() {
                                if (selected) {
                                  selectedIds.remove(p.id);
                                } else {
                                  selectedIds.add(p.id);
                                }
                              });
                            },
                            onOpenDetail: () => Navigator.pushNamed(
                                context, '/detail',
                                arguments: p),
                          );
                        },
                      ),
          ),
        ],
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

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.red,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () {
              if (selectedIds.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Pilih produk terlebih dahulu")),
                );
                return;
              }

              final cartModel = context.read<CartModel>();

              for (final p in products.where(
                  (item) => selectedIds.contains(item.id))) {
                cartModel.add(p);
              }

              final added = selectedIds.length;
              selectedIds.clear();
              setState(() {});

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("$added produk ditambahkan ke keranjang")),
              );

              Navigator.pushNamed(context, '/cart');
            },
            child: const Text(
              "Tambahkan keranjang",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
        ),
      ),
    );
  }
}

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
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                )
              ],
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
                            const Icon(Icons.image_not_supported,
                                size: 48, color: Colors.black54),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black,
                      fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green[400],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    priceText,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          if (selected)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.check_circle,
                        color: Colors.greenAccent, size: 28),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
