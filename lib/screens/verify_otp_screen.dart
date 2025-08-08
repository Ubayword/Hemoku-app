// lib/screens/verify_otp_screen.dart
import 'package:flutter/material.dart';
import 'package:hemoku/screens/reset_password_screen.dart'; // Impor halaman baru
import 'package:hemoku/services/api_service.dart';
import 'package:hemoku/widgets/primary_button.dart';
import 'package:pinput/pinput.dart';

class VerifyOtpScreen extends StatefulWidget {
  final String email;
  const VerifyOtpScreen({super.key, required this.email});

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final _pinController = TextEditingController();
  bool _isLoading = false;

  void _verify() async {
    setState(() { _isLoading = true; });
    try {
      final token = await ApiService().verifyOtp(
        email: widget.email,
        otp: _pinController.text,
      );

      // Jika berhasil, pindah ke halaman reset password
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ResetPasswordScreen(
            email: widget.email,
            resetToken: token,
          ),
        ),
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
      appBar: AppBar(title: const Text('Verifikasi Kode')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // ... (UI tidak berubah)
            Pinput(
              controller: _pinController,
              length: 6, // Sesuaikan panjang OTP dari email
            ),
            const SizedBox(height: 40),
            PrimaryButton(
              text: _isLoading ? 'Memverifikasi...' : 'Verifikasi',
              onPressed: _isLoading ? () {} : _verify,
            ),
          ],
        ),
      ),
    );
  }
}