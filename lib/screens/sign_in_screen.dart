import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';
import 'package:wisata_candi/services/crypto_service.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final Logger _logger = Logger();
  bool _obscurePassword = true;
  String? errorText;

  Future<void> signIn() async {
    if (usernameController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      setState(() => errorText = 'Nama pengguna dan kata sandi wajib diisi.');
      return;
    }

    try {
      final preferences = await SharedPreferences.getInstance();
      final crypto = await CryptoService.create();
      final savedUsername = await crypto.decryptText(
        preferences.getString('username'),
      );
      final savedPassword = await crypto.decryptText(
        preferences.getString('password'),
      );
      if (savedUsername == null || savedPassword == null) {
        if (!mounted) return;
        _logger.w('Percobaan masuk tanpa data akun tersimpan.');
        setState(
          () => errorText = 'Belum ada akun yang tersimpan. Silakan Sign Up.',
        );
        return;
      }
      if (usernameController.text.trim() != savedUsername ||
          passwordController.text != savedPassword) {
        if (!mounted) return;
        _logger.w('Percobaan masuk dengan kredensial yang salah.');
        setState(() => errorText = 'Nama pengguna atau kata sandi salah.');
        return;
      }

      final saved = await preferences.setBool('isSignedIn', true);
      if (!mounted) return;
      if (!saved) {
        setState(() => errorText = 'Status masuk gagal disimpan.');
        return;
      }
      _logger.i('Masuk ke Wisata Candi berhasil.');
      setState(() => errorText = null);
      Navigator.popUntil(context, ModalRoute.withName('/'));
    } catch (error) {
      _logger.e('Proses masuk gagal.', error: error);
      if (!mounted) return;
      setState(() => errorText = 'Terjadi kesalahan saat masuk.');
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign In')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              TextField(
                controller: usernameController,
                decoration: const InputDecoration(
                  labelText: 'Nama pengguna',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Kata sandi',
                  errorText: errorText,
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    tooltip: _obscurePassword
                        ? 'Tampilkan kata sandi'
                        : 'Sembunyikan kata sandi',
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: signIn,
                  child: const Text('Sign In'),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/signup'),
                child: const Text('Belum punya akun? Sign Up'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
