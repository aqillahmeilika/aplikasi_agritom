// lib/pages/login_page.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme.dart';
import '../widgets/primery_button.dart';
import '../services/auth_service.dart';
import '../model/user.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailC = TextEditingController();
  final passC = TextEditingController();
  bool show = false;
  bool _isProcessing = false;

  final AuthService _auth = AuthService();

  @override
  void initState() {
    super.initState();
    _checkAlreadyLoggedIn();
  }

  Future<void> _checkAlreadyLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getInt('user_id') ?? 0;
    if (uid > 0) {
      // user sudah login -> langsung ke category
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/category');
      }
    }
  }

  @override
  void dispose() {
    emailC.dispose();
    passC.dispose();
    super.dispose();
  }

  Future<void> _doLogin() async {
    final email = emailC.text.trim();
    final pass = passC.text;

    if (email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email & Password wajib diisi')));
      return;
    }

    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Format email tidak valid')));
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final User? user = await _auth.login(email, pass);
      if (user != null) {
        // simpan session
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_id', user.id ?? 0);
        await prefs.setString('user_email', user.email);
        await prefs.setString('user_name', user.name);

        // navigasi ke beranda (category)
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/category');
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email atau password salah')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error login: $e')));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  InputDecoration _decor(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.red,
      appBar: AppBar(
        leading: const BackButton(),
        backgroundColor: AppTheme.red,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // Logo
            Center(
              child: Image.asset(
                'assets/images/logo_farmer.png',
                height: 120,
              ),
            ),
            const SizedBox(height: 16),

            // Judul
            Center(
              child: Text('LOGIN', style: AppTheme.title(26)),
            ),
            const SizedBox(height: 20),

            // Input email
            TextField(
              controller: emailC,
              keyboardType: TextInputType.emailAddress,
              decoration: _decor('yourmail@mail.com'),
            ),
            const SizedBox(height: 16),

            // Input password
            TextField(
              controller: passC,
              obscureText: !show,
              decoration: _decor('your password').copyWith(
                suffixIcon: IconButton(
                  icon: Icon(show ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => show = !show),
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Tombol Login
            PrimaryButton(
              label: _isProcessing ? 'Memproses...' : 'Login',
              onPressed: _isProcessing ? null : _doLogin,
            ),
            const SizedBox(height: 20),

            // Tautan ke Register
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Belum punya akun? ', style: AppTheme.body(13)),
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/register'),
                  child: Text(
                    'Register',
                    style: AppTheme.body(13, FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

