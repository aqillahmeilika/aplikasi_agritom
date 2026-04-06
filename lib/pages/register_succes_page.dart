// lib/pages/register_success_page.dart
import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/primery_button.dart';

class RegisterSuccessPage extends StatelessWidget {
  const RegisterSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final shortest = size.shortestSide;

    // Responsif ukuran
    final double logoSize = (shortest * 0.35).clamp(160.0, 240.0);
    final double iconSize = (shortest * 0.28).clamp(120.0, 200.0);
    final double titleSize = (shortest * 0.08).clamp(20.0, 28.0);

    return Scaffold(
      backgroundColor: AppTheme.red,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo petani
                Image.asset(
                  'assets/images/logo_farmer.png',
                  height: logoSize,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 32),

                // Ikon sukses
                Icon(
                  Icons.check_circle,
                  size: iconSize,
                  color: Colors.white,
                ),
                const SizedBox(height: 24),

                Text(
                  'REGISTER BERHASIL',
                  style: AppTheme.title(titleSize),
                ),
                const SizedBox(height: 36),

                // Tombol besar (full width)
                SizedBox(
                  width: double.infinity, // lebar penuh
                  child: PrimaryButton(
                    label: 'Selanjutnya',
                    padding: const EdgeInsets.symmetric(
                        vertical: 20), // tinggi tombol lebih besar
                    onPressed: () {
                      Navigator.pushNamedAndRemoveUntil(
                          context, '/login', (_) => false);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
