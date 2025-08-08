// lib/screens/reset_password_screen.dart
import 'package:flutter/material.dart';
import 'package:hemoku/screens/login_screen.dart';
import 'package:hemoku/services/api_service.dart';
import 'package:hemoku/widgets/primary_button.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;
  final String resetToken;

  const ResetPasswordScreen({
    super.key,
    required this.email,
    required this.resetToken,
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  void _resetPassword() async {
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Konfirmasi kata sandi tidak cocok.')));
      return;
    }

    setState(() { _isLoading = true; });
    try {
      await ApiService().resetPassword(
        email: widget.email,
        resetToken: widget.resetToken,
        password: _passwordController.text,
        passwordConfirmation: _confirmPasswordController.text,
      );

       if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kata sandi berhasil direset! Silakan login.')));
      // Kembali ke halaman login
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Atur Kata Sandi Baru')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: 'Kata Sandi Baru'),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _confirmPasswordController,
              decoration: const InputDecoration(labelText: 'Konfirmasi Kata Sandi Baru'),
              obscureText: true,
            ),
            // --- PERBAIKAN DI SINI ---
            const SizedBox(height: 40), // Ganti Spacer dengan SizedBox
            // -------------------------
            PrimaryButton(
              text: _isLoading ? 'Menyimpan...' : 'Simpan Kata Sandi',
              onPressed: _isLoading ? () {} : _resetPassword,
            ),
          ],
        ),
      ),
    );
  }
}