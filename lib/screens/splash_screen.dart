// lib/screens/splash_screen.dart

import 'package:flutter/material.dart';
import 'package:hemoku/screens/login_screen.dart';
import 'package:hemoku/screens/main_page.dart';
import 'package:hemoku/services/auth_service.dart';
import 'package:hemoku/utils/app_colors.dart';
import 'package:hemoku/utils/global_keys.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    // Beri waktu 4 detik agar pengguna sempat membaca
    await Future.delayed(const Duration(seconds: 4));

    if (!mounted) return;

    final bool isLoggedIn = await AuthService.instance.verifyLoginStatus();

    if (!mounted) return;

    if (isLoggedIn) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => MainPage(key: mainPageKey)),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryRed,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Bagian Utama: Logo dan Nama Aplikasi di Tengah
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image(
                  image: const AssetImage('assets/images/blood_white.png'),
                  width: 100,
                ),
                const SizedBox(height: 20),
                const Text(
                  'HemoKu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 52,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'v1.0.1',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Bagian Bawah: Informasi Tim Peneliti
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 50.0, left: 20, right: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Didukung oleh Tim Peneliti:',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Ns. Rafika Dora Wijaya, SKep, MKep',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
                  ),
                  const Text(
                    'Ns.Ratumas Ratih Puspita, SKep, MKep',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
                  ),
                  const Text(
                    'Rohanah, SST, SKM, MKM.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}