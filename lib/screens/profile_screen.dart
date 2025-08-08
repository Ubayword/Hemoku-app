// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:hemoku/models/user_model.dart';
import 'package:hemoku/screens/account_settings_screen.dart';
import 'package:hemoku/screens/login_screen.dart';
import 'package:hemoku/screens/screening_history_screen.dart';
import 'package:hemoku/services/auth_service.dart';
import 'package:hemoku/utils/app_colors.dart';
import 'package:hemoku/utils/global_keys.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<UserModel?> _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = AuthService.instance.fetchAndSetCurrentUser();
  }

  // Fungsi untuk kembali ke tab Home
  void _navigateToHome() {
    mainPageKey.currentState?.changeTab(0); // Pindah ke tab Home
    // Jika halaman ini dibuka di atas (pushed), tutup halaman ini
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  void _logout() async {
    // Tampilkan dialog konfirmasi sebelum logout
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar dari akun Anda?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Keluar')),
        ],
      ),
    );

    if (confirm == true) {
      await AuthService.instance.logout();
      if (!mounted) return;
      // Kembali ke halaman login dan hapus semua halaman sebelumnya
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Gunakan WillPopScope untuk menangani tombol kembali fisik
    return PopScope(
  canPop: false, // Mencegah aksi pop default
  onPopInvokedWithResult: (bool didPop, dynamic result) { // Ganti nama dan tambahkan 'result'
  if (didPop) return;
  _navigateToHome();
},
      child: Scaffold(
        appBar: AppBar(
          // Tambahkan tombol kembali manual
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _navigateToHome,
          ),
        title: const Text('Profil Saya', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      backgroundColor: Colors.grey.shade100,
      body: FutureBuilder<UserModel?>(
        future: _userFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('Gagal memuat data profil.'));
          }
          // Memanggil _buildProfileView dengan argumen 'user'
          return _buildProfileView(snapshot.data!);
        },
       ),
    )
    );  
  }

  Widget _buildProfileView(UserModel user) {
    return RefreshIndicator(
      onRefresh: () async {
        setState(() {
          _userFuture = AuthService.instance.fetchAndSetCurrentUser();
        });
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildProfileCard(user),
            const SizedBox(height: 20),
            _buildInfoCard(
              title: 'Progress Kesehatan Saya',
              items: {
                'Terakhir tes mandiri': user.healthProgress?.lastScreeningDate ?? 'N/A',
                'Status': user.healthProgress?.status ?? 'N/A',
                'Saran': user.healthProgress?.suggestion ?? 'N/A',
              },
              actionText: 'Lihat Riwayat Lengkap',
              onActionTapped: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ScreeningHistoryScreen()),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildInfoCard(
              title: 'Status Minum Obat',
              items: {
                'Terakhir Minum obat': user.medicationStatus?.lastTakenTime ?? 'N/A',
                'Progress runtutan': user.medicationStatus?.consecutiveProgress ?? 'N/A',
                'Pemberitahuan alarm': user.medicationStatus?.alarmNotification ?? 'Tidak Aktif',
              },
            ),
            const SizedBox(height: 20),
             _buildSettingsTile(),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.exit_to_app, color: Colors.white),
              label: const Text('Keluar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryRed,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
             const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(UserModel user) {
    String age = 'N/A';
    if (user.birthDate != null) {
      final birthDate = DateTime.parse(user.birthDate!);
      final today = DateTime.now();
      age = (today.year - birthDate.year).toString();
    }

    return Card(
      elevation: 0,
      color: AppColors.primaryRed.withAlpha(13), // 0.05 * 255 = 1
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Row(
          children: [
            const CircleAvatar(radius: 30, child: Icon(Icons.person, size: 30)),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.fullname, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  Text('$age Tahun, ${user.gender == 'female' ? 'Perempuan' : 'Laki-Laki'}'),
                  Text('ID: ${user.email}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.edit, color: Colors.white),
              style: IconButton.styleFrom(backgroundColor: AppColors.primaryRed),
            ),
          ],
        ),
      ),
    );
  }

 Widget _buildInfoCard({
    required String title,
    required Map<String, String> items,
    String? actionText,
    VoidCallback? onActionTapped,
  }) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const Divider(height: 20),
            // Memperbaiki warning 'unnecessary toList'
            ...items.entries.map((entry) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${entry.key} : ', style: const TextStyle(color: Colors.grey)),
                  Expanded(child: Text(entry.value, style: const TextStyle(fontWeight: FontWeight.w500))),
                ],
              ),
            )),
            if (actionText != null && onActionTapped != null)
              Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: onActionTapped,
                    child: Text(
                      actionText,
                      style: const TextStyle(color: AppColors.primaryRed, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTile() {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: const Icon(Icons.settings_outlined, color: Colors.grey),
        title: const Text('Pengaturan Akun', style: TextStyle(fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const AccountSettingsScreen()));
        },
      ),
    );
  }
}