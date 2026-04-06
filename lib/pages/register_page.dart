// lib/pages/register_page.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme.dart';
import '../widgets/primery_button.dart';
import '../services/auth_service.dart';
import '../model/user.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final passC = TextEditingController();
  final pass2C = TextEditingController();

  bool show1 = false;
  bool show2 = false;
  bool _isProcessing = false;

  final AuthService _auth = AuthService();

  @override
  void dispose() {
    nameC.dispose();
    emailC.dispose();
    passC.dispose();
    pass2C.dispose();
    super.dispose();
  }

  String? _validateInputs() {
    final name = nameC.text.trim();
    final email = emailC.text.trim();
    final pass = passC.text;
    final pass2 = pass2C.text;

    if (name.isEmpty) return 'Masukkan nama lengkap';
    if (email.isEmpty) return 'Masukkan email';
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(email)) return 'Email tidak valid';
    if (pass.isEmpty) return 'Masukkan password';
    if (pass.length < 6) return 'Password minimal 6 karakter';
    if (pass != pass2) return 'Password tidak cocok';
    return null;
  }

  Future<void> _doRegister() async {
    final validationError = _validateInputs();
    if (validationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(validationError)));
      return;
    }

    setState(() => _isProcessing = true);

    final name = nameC.text.trim();
    final email = emailC.text.trim();
    final pass = passC.text;

    try {
      // registerUser returns: >0 id, -2 email exists, -1 error
      final int res = await _auth.registerUser(name, email, pass);

      if (res > 0) {
        // registration succeeded — perform auto-login to get User object
        final User? user = await _auth.login(email, pass);
        if (user != null) {
          // save session to SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setInt('user_id', user.id ?? res); // fallback to res
          await prefs.setString('user_email', user.email);
          await prefs.setString('user_name', user.name);

          // Navigate to category (home) and remove previous routes
          if (!mounted) return;
          Navigator.pushNamedAndRemoveUntil(context, '/category', (route) => false);
          return;
        } else {
          // unlikely — but go to login page with message
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Register berhasil. Silakan login.')));
          Navigator.pushReplacementNamed(context, '/login');
          return;
        }
      } else if (res == -2) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email sudah terdaftar.')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal register. Silakan coba lagi.')));
      }
    } catch (e, st) {
      // unexpected error
      debugPrint('ERROR register: $e\n$st');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.red,
      appBar: AppBar(
        backgroundColor: AppTheme.red,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // Logo di atas
            Center(
              child: Image.asset(
                'assets/images/logo_farmer.png',
                height: 120,
              ),
            ),
            const SizedBox(height: 10),

            // Judul
            Center(
              child: Text(
                'REGISTER',
                style: AppTheme.title(28),
              ),
            ),

            const SizedBox(height: 18),

            // Nama
            _field('Nama', nameC, hint: 'Masukkan nama lengkap'),
            const SizedBox(height: 12),

            // Email
            _field('Email', emailC,
                type: TextInputType.emailAddress,
                hint: 'contoh@email.com'),
            const SizedBox(height: 12),

            // Password
            _field('Password', passC,
                obscure: !show1,
                onToggle: () => setState(() => show1 = !show1),
                hint: 'Minimal 6 karakter'),
            const SizedBox(height: 12),

            // Konfirmasi Password
            _field('Konfirmasi Password', pass2C,
                obscure: !show2,
                onToggle: () => setState(() => show2 = !show2),
                hint: 'Ulangi password'),

            const SizedBox(height: 24),

            // Tombol Register
            PrimaryButton(
              label: _isProcessing ? 'Memproses...' : 'REGISTER',
              onPressed: _isProcessing ? null : _doRegister,
            ),
          ],
        ),
      ),
    );
  }

  // Widget field input
  Widget _field(
    String label,
    TextEditingController controller, {
    String? hint,
    TextInputType? type,
    bool obscure = false,
    VoidCallback? onToggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.body(15, FontWeight.w700),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: type,
          obscureText: obscure,
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: onToggle == null
                ? null
                : IconButton(
                    onPressed: onToggle,
                    icon: Icon(
                      obscure ? Icons.visibility : Icons.visibility_off,
                      color: Colors.grey[700],
                    ),
                  ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}
