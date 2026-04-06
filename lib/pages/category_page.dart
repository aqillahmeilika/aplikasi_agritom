import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _checkAdminStatus();
  }

  Future<void> _checkAdminStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final isAdmin = prefs.getBool('is_admin') ?? false;
    if (mounted) {
      setState(() {
        _isAdmin = isAdmin;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.red,
      appBar: AppBar(
        backgroundColor: AppTheme.red,
        elevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/logo_farmer.png', height: 36),
            const SizedBox(width: 10),
            const Text(
              'AGRITOM',
              style: TextStyle(
                color: Colors.white,   // <<< UBAH PUTIH
                fontWeight: FontWeight.w700,
                fontSize: 22,          // <<< DIBESARKAN
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.person, color: Colors.white), // <<< PUTIH
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
          ),
        ],
        leading: const SizedBox.shrink(),
      ),

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),

              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 10),

                  // === JUDUL KATEGORI DI PERBESAR & NAIKKAN ===
                  Text(
                    'KATEGORI',
                    style: AppTheme.title(34).copyWith(
                      color: Colors.white,   // <<< PUTIH
                      fontSize: 34,          // <<< PERBESAR
                      letterSpacing: 1.4,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // === GRID KATEGORI ===
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const gap = 22.0;
                      final tileWidth = (constraints.maxWidth - gap) / 2;
                      final imgPadding = tileWidth * 0.08;

                      Widget buildCategoryTile({
                        required String image,
                        required String label,
                        required String categoryName,
                      }) {
                        return InkWell(
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              '/fresh-category',
                              arguments: categoryName,
                            );
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: SizedBox(
                            width: tileWidth,
                            child: Column(
                              children: [
                                Container(
                                  width: tileWidth,
                                  height: tileWidth,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  padding: EdgeInsets.all(imgPadding),
                                  child: Image.asset(image, fit: BoxFit.contain),
                                ),
                                const SizedBox(height: 12),

                                // === TEKS KATEGORI DIBESARKAN ===
                                Text(
                                  label,
                                  style: AppTheme.body(
                                    18,               // <<< PERBESAR
                                    FontWeight.w700,
                                    Colors.white,     // <<< PUTIH
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          buildCategoryTile(
                            image: 'assets/images/tomatsegar_farmer.png',
                            label: 'Tomat Segar',
                            categoryName: 'Tomat Segar',
                          ),
                          const SizedBox(width: gap),
                          buildCategoryTile(
                            image: 'assets/images/olahantomat_farmer.png',
                            label: 'Olahan Tomat',
                            categoryName: 'Olahan Tomat',
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 50),

                  // === TOMBOL ADMIN ===
                  if (_isAdmin)
                    ElevatedButton.icon(
                      icon: const Icon(Icons.admin_panel_settings, color: Colors.white),
                      label: const Text(
                        'Masuk ke Panel Admin',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,                    // <<< PUTIH
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pushNamed(context, '/admin-dashboard');
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
