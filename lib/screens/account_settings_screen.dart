// lib/screens/account_settings_screen.dart
import 'package:flutter/material.dart';
import 'package:hemoku/screens/change_password_screen.dart';
import 'package:hemoku/screens/login_screen.dart';
import 'package:hemoku/services/api_service.dart';
import 'package:hemoku/services/auth_service.dart';
import 'package:hemoku/utils/app_colors.dart';

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});

  // --- FUNGSI UNTUK MENGELOLA PROSES HAPUS AKUN ---
  void _deleteAccount(BuildContext context) async {
    // Tampilkan dialog konfirmasi terlebih dahulu
    final bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Akun'),
        content: const Text('Apakah Anda yakin ingin menghapus akun Anda secara permanen? Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    // Jika pengguna menekan "Hapus"
    if (confirm == true) {
      try {
        // Panggil API untuk menghapus akun di server
        await ApiService().deleteAccount();
        // Lakukan logout di sisi klien setelah berhasil
        await AuthService.instance.logout();
        
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Akun berhasil dihapus.')));
        
        // Arahkan kembali ke halaman login dan hapus semua halaman sebelumnya
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false
        );

      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Akun'),
      ),
      backgroundColor: Colors.white,
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.lock_outline, color: AppColors.primaryRed),
            title: const Text('Ubah Kata Sandi'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ChangePasswordScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: AppColors.primaryRed),
            title: const Text('Hapus Akun'),
            tileColor: AppColors.primaryRed.withAlpha(25),
            // Panggil fungsi _deleteAccount saat ditekan
            onTap: () => _deleteAccount(context),
          ),
        ],
      ),
    );
  }
}