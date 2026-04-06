import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // ✅ Import Provider
import '../db/db_helper.dart';
import '../theme.dart';
import '../model/product_notifier.dart'; // ✅ Import Notifier

class AdminProductsPage extends StatefulWidget {
  const AdminProductsPage({super.key});

  @override
  State<AdminProductsPage> createState() => _AdminProductsPageState();
}

class _AdminProductsPageState extends State<AdminProductsPage> {
  final DbHelper _dbHelper = DbHelper();
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _filteredProducts = [];
  bool _loading = true;

  final TextEditingController _searchCtrl = TextEditingController();

  // 🔥 Filter kategori
  String _selectedCategory = 'Semua';
  final List<String> _categories = [
    'Semua',
    'Tomat Segar',
    'Olahan Tomat',
  ];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _loading = true);
    final data = await _dbHelper.getAllProducts();

    setState(() {
      _products = data;
      _filteredProducts = data;
      _loading = false;
    });
  }

  // ============================================================
  //  🔍 SEARCH FILTER
  // ============================================================
  void _filterProducts(String query) {
    final keyword = query.toLowerCase();

    setState(() {
      _filteredProducts = _products.where((p) {
        final name = (p['name'] ?? '').toString().toLowerCase();
        final category = (p['category'] ?? '').toString().toLowerCase();

        final matchName = name.contains(keyword);
        final matchSearchCategory = category.contains(keyword);

        final matchDropdownCategory =
            _selectedCategory == "Semua" ||
            category == _selectedCategory.toLowerCase();

        return (matchName || matchSearchCategory) && matchDropdownCategory;
      }).toList();
    });
  }

  // ============================================================
  //  🖼️ MAPPING GAMBAR OTOMATIS (SUDAH DITAMBAHKAN)
  // ============================================================
  String _getProductImage(String name) {
    final lower = name.toLowerCase();

    // Produk olahan
    if (lower.contains('acar')) return 'assets/images/acartomat_farmer.png';
    if (lower.contains('jus')) return 'assets/images/justomat_farmer.png';
    if (lower.contains('cherry')) return 'assets/images/tomatcherry_farmer.png';
    if (lower.contains('plum') || lower.contains('roma'))
      return 'assets/images/tomatplum_farmer.png';
    if (lower.contains('organik')) return 'assets/images/tomatorganik_farmer.png';
    if (lower.contains('hijau')) return 'assets/images/tomathijau_farmer.png';
    if (lower.contains('kupas')) return 'assets/images/tomatkupas_farmer.png';
    if (lower.contains('saus')) return 'assets/images/saustomat_farmer.png';

    // 🔥 Tambahan permintaan
    if (lower.contains('banyuwangi'))
      return 'assets/images/tomatbanyuwangi_farmer.png';

    if (lower.contains('whole') || lower.contains('wholetomat'))
      return 'assets/images/whole_tomat_farmer.png';

    // Default
    return 'assets/images/logo_farmer.png';
  }

  // ============================================================
  //  ➕ TAMBAH PRODUK
  // ============================================================
  Future<void> _addProductDialog() async {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final categoryCtrl = TextEditingController();
    final stockCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Produk Baru'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama Produk')),
              TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Harga')),
              TextField(controller: categoryCtrl, decoration: const InputDecoration(labelText: 'Kategori')),
              TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stok')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              final price = double.tryParse(priceCtrl.text) ?? 0;
              final category = categoryCtrl.text.trim();
              final stock = int.tryParse(stockCtrl.text) ?? 0;

              if (name.isEmpty || price <= 0) return;

              final imagePath = _getProductImage(name);

              await _dbHelper.insertProduct({
                'name': name,
                'price': price,
                'category': category,
                'stock': stock,
                'image': imagePath,
              });

              if (context.mounted) context.read<ProductNotifier>().notifyProductChange();

              Navigator.pop(context);
              _loadProducts();

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('✅ Produk berhasil ditambahkan')),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  // ============================================================
  //  ✏️ EDIT PRODUK
  // ============================================================
  Future<void> _editProductDialog(Map<String, dynamic> product) async {
    final nameCtrl = TextEditingController(text: product['name']);
    final priceCtrl = TextEditingController(text: product['price'].toString());
    final categoryCtrl = TextEditingController(text: product['category']);
    final stockCtrl = TextEditingController(text: product['stock']?.toString() ?? '0');

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Produk'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama Produk')),
              TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Harga')),
              TextField(controller: categoryCtrl, decoration: const InputDecoration(labelText: 'Kategori')),
              TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stok')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              final price = double.tryParse(priceCtrl.text) ?? 0;
              final category = categoryCtrl.text.trim();
              final stock = int.tryParse(stockCtrl.text) ?? 0;

              final imagePath = _getProductImage(name);

              await _dbHelper.updateProduct(product['id'], {
                'name': name,
                'price': price,
                'category': category,
                'stock': stock,
                'image': imagePath,
              });

              if (context.mounted) context.read<ProductNotifier>().notifyProductChange();

              Navigator.pop(context);
              _loadProducts();

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('✏️ Produk berhasil diperbarui')),
              );
            },
            child: const Text('Simpan Perubahan'),
          ),
        ],
      ),
    );
  }

  // ============================================================
  //  🗑️ DELETE PRODUK
  // ============================================================
  void _showDeleteDialog(Map<String, dynamic> product) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Yakin ingin menghapus produk "${product['name']}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              await _deleteProduct(product['id']);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProduct(int id) async {
    await _dbHelper.deleteProductById(id);

    if (context.mounted) context.read<ProductNotifier>().notifyProductChange();

    _loadProducts();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('🗑️ Produk berhasil dihapus')),
    );
  }

  // ============================================================
  //  🧱 ITEM TILE PRODUK
  // ============================================================
  Widget _buildProductCard(Map<String, dynamic> product) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            (product['image'] != null && product['image'].toString().isNotEmpty)
                ? product['image']
                : 'assets/images/logo_farmer.png',
            width: 60,
            height: 60,
            fit: BoxFit.cover,
          ),
        ),
        title: Text(product['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          'Harga: Rp${product['price']} | Stok: ${product['stock']} | Kategori: ${product['category']}',
          style: const TextStyle(fontSize: 13),
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            if (value == 'edit') {
              _editProductDialog(product);
            } else if (value == 'delete') {
              _showDeleteDialog(product);
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Text('Edit')),
            const PopupMenuItem(value: 'delete', child: Text('Hapus')),
          ],
        ),
      ),
    );
  }

  // ============================================================
  //  🧱 UI
  // ============================================================
  @override
  Widget build(BuildContext context) {
    final primary = AppTheme.red;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primary,
        title: const Text('Kelola Produk'),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadProducts),
        ],
      ),
      backgroundColor: Colors.grey.shade100,

      floatingActionButton: FloatingActionButton(
        backgroundColor: primary,
        onPressed: _addProductDialog,
        tooltip: 'Tambah Produk',
        child: const Icon(Icons.add),
      ),

      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // ============================================================
                // 🔍 SEARCH BAR
                // ============================================================
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: "Cari produk...",
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: _filterProducts,
                  ),
                ),

                // ============================================================
                // 🔽 FILTER KATEGORI DROPDOWN
                // ============================================================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedCategory,
                        items: _categories
                            .map((c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(c),
                                ))
                            .toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedCategory = val!;
                          });
                          _filterProducts(_searchCtrl.text);
                        },
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // ============================================================
                // 📦 LIST PRODUK
                // ============================================================
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadProducts,
                    child: _filteredProducts.isEmpty
                        ? const Center(child: Text('Tidak ada produk ditemukan 😴'))
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _filteredProducts.length,
                            itemBuilder: (_, i) =>
                                _buildProductCard(_filteredProducts[i]),
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}
