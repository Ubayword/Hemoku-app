// lib/screens/login_screen.dart

import 'package:flutter/material.dart';
import 'package:hemoku/models/user_model.dart';
import 'package:hemoku/screens/main_page.dart';
import 'package:hemoku/screens/register_screen.dart';
import 'package:hemoku/screens/forgot_password_screen.dart';
import 'package:hemoku/services/api_service.dart';
import 'package:hemoku/services/auth_service.dart';
import 'package:hemoku/utils/app_colors.dart';
import 'package:hemoku/utils/global_keys.dart';
import 'package:hemoku/widgets/custom_text_field.dart';
import 'package:hemoku/widgets/primary_button.dart';
import 'package:dio/dio.dart';

enum LoginMethod { email, phone }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  String _errorMessage = '';
  bool _isLoading = false;
  
  LoginMethod _selectedMethod = LoginMethod.email;

  void _login() async {
    setState(() { _isLoading = true; _errorMessage = ''; });

      try {
      final apiService = ApiService();
      final responseData = await apiService.login(
        // Kirim email HANYA jika metode email yang dipilih
        email: _selectedMethod == LoginMethod.email ? _emailController.text : null,
        // Kirim nomor telepon HANYA jika metode telepon yang dipilih
        phoneNumber: _selectedMethod == LoginMethod.phone ? _phoneController.text : null,
        password: _passwordController.text,
      );


      final String token = responseData['access_token'];
      final Map<String, dynamic> userData = responseData['user'];
      await AuthService.instance.saveToken(token);
      
      final user = UserModel.fromJson(userData);
      AuthService.instance.currentUser = user;

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => MainPage(key: mainPageKey)),
        (Route<dynamic> route) => false,
      );

    } catch (e) {
      if (e is DioException && e.response?.statusCode == 401) {
        setState(() {
          _errorMessage = 'Email/Telepon atau kata sandi salah.';
        });
      } else {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    } finally {
      if(mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 80),
              Image.asset('assets/images/blood_red.png', height: 80),
              const Text('HemoKu', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: AppColors.primaryRed)),
              const SizedBox(height: 20),
              const Text('Selamat Datang!', style: TextStyle(fontSize: 18, color: Colors.grey)),
              const SizedBox(height: 30),

              // --- Tombol Pilihan Email/Telepon ---
              ToggleButtons(
                isSelected: [_selectedMethod == LoginMethod.email, _selectedMethod == LoginMethod.phone],
                onPressed: (index) {
                  setState(() {
                    _selectedMethod = index == 0 ? LoginMethod.email : LoginMethod.phone;
                  });
                },
                borderRadius: BorderRadius.circular(8.0),
                selectedColor: Colors.white,
                fillColor: AppColors.primaryRed,
                children: const [
                  Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Email')),
                  Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Telepon')),
                ],
              ),
              const SizedBox(height: 10),

              // --- Input Dinamis ---
              if (_selectedMethod == LoginMethod.email)
                CustomTextField(controller: _emailController, hintText: 'Email Anda', icon: Icons.email_outlined)
              else
                CustomTextField(controller: _phoneController, hintText: 'Nomor Telepon Anda', icon: Icons.phone_outlined),
              
              CustomTextField(controller: _passwordController, hintText: 'Kata Sandi', icon: Icons.lock_outline, isPassword: true),
              
              if (_errorMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 5.0, top: 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(_errorMessage, style: const TextStyle(color: Colors.red, fontSize: 14)),
                  ),
                ),
              const SizedBox(height: 20),
              PrimaryButton(
                text: _isLoading ? 'Memproses...' : 'Masuk',
                onPressed: _isLoading ? () {} : _login,
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()));
                },
                child: const Text('Lupa Password?', style: TextStyle(color: AppColors.primaryRed)),
              ),
              const SizedBox(height: 40),
              const Text("Atau", style: TextStyle(color: Colors.grey)),
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const RegisterScreen()),
                  );
                },
                child: const Text('Tekan disini untuk mendaftar', style: TextStyle(color: AppColors.primaryRed, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}