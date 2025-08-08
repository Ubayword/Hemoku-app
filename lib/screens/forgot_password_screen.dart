// lib/screens/forgot_password_screen.dart

import 'package:flutter/material.dart';
import 'package:hemoku/screens/verify_otp_screen.dart';
import 'package:hemoku/services/api_service.dart';
import 'package:hemoku/widgets/custom_text_field.dart';
import 'package:hemoku/widgets/primary_button.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _isLoading = false;

  void _sendOtp() async {
    setState(() { _isLoading = true; });
    try {
      await ApiService().sendForgotPasswordOtp(email: _emailController.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kode OTP terkirim!')));
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => VerifyOtpScreen(email: _emailController.text)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lupa Kata Sandi')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // ... (UI lainnya tidak berubah)
            CustomTextField(controller: _emailController, hintText: 'Email Anda', icon: Icons.email_outlined),
            const SizedBox(height: 20),
            PrimaryButton(
              text: _isLoading ? 'Mengirim...' : 'Kirim Kode',
              onPressed: _isLoading ? () {} : _sendOtp,
            ),
          ],
        ),
      ),
    );
  }
}