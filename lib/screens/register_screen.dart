// lib/screens/register_screen.dart

import 'package:flutter/material.dart';
import 'package:hemoku/utils/app_colors.dart';
import 'package:hemoku/widgets/custom_text_field.dart';
import 'package:hemoku/widgets/primary_button.dart';
import 'package:hemoku/services/api_service.dart';

enum RegistrationMethod { email, phone }

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController(); // Controller baru
  final _dobController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  String? _selectedGender;
  
  RegistrationMethod _selectedMethod = RegistrationMethod.email; // State untuk pilihan

  // --- FUNGSI BARU UNTUK MEMILIH TANGGAL ---
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 15)), // Inisial 15 tahun lalu
      firstDate: DateTime(1950), // Batas awal tahun
      lastDate: DateTime.now(), // Batas akhir hari ini
    );
    if (picked != null) {
      setState(() {
        // Format tanggal menjadi YYYY-MM-DD sesuai kebutuhan API
        _dobController.text = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }
  // ------------------------------------------

  void _register() async {
    if (_namaController.text.isEmpty || 
        (_selectedMethod == RegistrationMethod.email && _emailController.text.isEmpty) ||
        (_selectedMethod == RegistrationMethod.phone && _phoneController.text.isEmpty) ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Semua kolom wajib diisi.')));
      return;
    }
    
    if (_selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Silakan pilih jenis kelamin.')));
      return;
    }

    // 2. Validasi Panjang Password
    if (_passwordController.text.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password minimal harus 8 karakter.')));
      return;
    }

    // 3. Validasi Konfirmasi Password
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Konfirmasi kata sandi tidak cocok.')));
      return;
    }

    // Jika semua validasi lolos, baru panggil API
    setState(() { _isLoading = true; });

    try {
      await ApiService().register(
        fullname: _namaController.text,
        gender: _selectedGender!,
        password: _passwordController.text,
        passwordConfirmation: _confirmPasswordController.text,
        birthDate: _dobController.text,
        email: _selectedMethod == RegistrationMethod.email ? _emailController.text : null,
        phoneNumber: _selectedMethod == RegistrationMethod.phone ? _phoneController.text : null,
      );
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pendaftaran berhasil! Silakan login.')));
      Navigator.of(context).pop();

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() { _isLoading = false; });
    }
  }

 @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Image.asset('assets/images/blood_red.png', height: 60),
              const Text('HemoKu', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.primaryRed)),
              const SizedBox(height: 30),

              // --- TOMBOL PILIHAN BARU ---
              ToggleButtons(
                isSelected: [_selectedMethod == RegistrationMethod.email, _selectedMethod == RegistrationMethod.phone],
                onPressed: (index) {
                  setState(() {
                    _selectedMethod = index == 0 ? RegistrationMethod.email : RegistrationMethod.phone;
                  });
                },
                borderRadius: BorderRadius.circular(8.0),
                selectedColor: Colors.white,
                fillColor: AppColors.primaryRed,
                children: const [
                  Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Email')),
                  Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Nomor Telepon')),
                ],
              ),
              const SizedBox(height: 10),

              // Form Pendaftaran
              CustomTextField(controller: _namaController, hintText: 'Nama Lengkap', icon: Icons.person_outline),
              _buildGenderSelector(),
              
              // --- INPUT DINAMIS BERDASARKAN PILIHAN ---
              if (_selectedMethod == RegistrationMethod.email)
                CustomTextField(controller: _emailController, hintText: 'Email Anda', icon: Icons.email_outlined)
              else
                CustomTextField(controller: _phoneController, hintText: 'Nomor Telepon Anda', icon: Icons.phone_outlined),

              CustomTextField(controller: _dobController, hintText: 'Tanggal Lahir Anda', icon: Icons.calendar_today_outlined, readOnly: true, onTap: () => _selectDate(context)),
              CustomTextField(controller: _passwordController, hintText: 'Kata Sandi', icon: Icons.lock_outline, isPassword: true, helperText: 'Minimal 8 karakter huruf dan angka',),
              CustomTextField(controller: _confirmPasswordController, hintText: 'Konfirmasi Kata Sandi', icon: Icons.lock_outline, isPassword: true),
              
              const SizedBox(height: 20),
              PrimaryButton(
                text: _isLoading ? 'Mendaftarkan...' : 'Daftar',
                onPressed: _isLoading ? () {} : _register,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ... (_buildGenderSelector tidak berubah)
  Widget _buildGenderSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 10.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: Colors.grey, width: 1.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _genderOption(icon: Icons.male, label: 'Laki-Laki'),
            _genderOption(icon: Icons.female, label: 'Perempuan'),
          ],
        ),
      ),
    );
  }

  Widget _genderOption({required IconData icon, required String label}) {
    return Row(
      children: [
        Radio<String>(
          value: label,
          groupValue: _selectedGender,
          onChanged: (String? value) {
            setState(() {
              _selectedGender = value;
            });
          },
          activeColor: AppColors.primaryRed,
        ),
        Icon(icon, color: Colors.grey),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }
}