// lib/screens/home_screen.dart (DINAMIS DENGAN API)

import 'package:flutter/material.dart';
import 'package:hemoku/models/user_model.dart'; // Impor model pengguna
import 'package:hemoku/screens/fact_myth_game_screen.dart';
import 'package:hemoku/screens/screening_screen.dart';
import 'package:hemoku/services/auth_service.dart'; // Impor auth service
import 'package:hemoku/utils/app_colors.dart';
import 'package:hemoku/utils/global_keys.dart';
import 'package:hemoku/widgets/primary_button.dart';
import 'package:hemoku/widgets/custom_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Ambil data pengguna yang sudah login dari AuthService
    final UserModel? user = AuthService.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Kirim data user ke widget header dan kartu
              CustomHeader(user: user),
              const SizedBox(height: 30),
              _buildWeeklyCheckupCard(context, user?.healthProgress),
              const SizedBox(height: 20),
              _buildFeatureGrid(context),
            ],
          ),
        ),
      ),
    );
  }

  // Widget untuk kartu pemeriksaan, kini menerima data HealthProgress
  Widget _buildWeeklyCheckupCard(BuildContext context, HealthProgress? healthProgress) {
    // Tampilkan status dari API, atau pesan default jika belum ada data
    final String statusText = healthProgress?.status ?? "Lakukan tes untuk melihat statusmu.";

    return Card(
      elevation: 0,
      color: const Color(0xFFFFF6F6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.favorite_border, color: AppColors.primaryRed, size: 30),
                SizedBox(width: 10),
                Text('Pemeriksaan Mingguanmu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              statusText, // <-- Data Dinamis
              style: const TextStyle(color: Colors.black54, fontStyle: FontStyle.italic)
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              text: 'Mulai Tes Sekarang!',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const ScreeningScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Widget untuk grid menu, tidak berubah
  Widget _buildFeatureGrid(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            _FeatureCard(icon: Icons.book_outlined, label: 'Edukasi', onTap: () => mainPageKey.currentState?.changeTab(1)),
            const SizedBox(width: 15),
            _FeatureCard(icon: Icons.notifications_outlined, label: 'Alarm', onTap: () => mainPageKey.currentState?.changeTab(3)),
          ],
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            _FeatureCard(icon: Icons.scale_outlined, label: 'Indeks Masa Tubuh', onTap: () => mainPageKey.currentState?.changeTab(2)),
            const SizedBox(width: 15),
            _FeatureCard(icon: Icons.volunteer_activism_outlined, label: 'Pesan Cintamu', onTap: () => mainPageKey.currentState?.changeTab(4)),
          ],
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            _FeatureCard(
              icon: Icons.contact_support_outlined,
              label: 'Game Fakta & Mitos',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const FactMythGameScreen()));
              },
            ),
          ],
        ),
      ],
    );
  }
}

// Widget _FeatureCard tidak berubah
class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _FeatureCard({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withAlpha(25),
                spreadRadius: 1,
                blurRadius: 10,
              )
            ],
          ),
          child: Column(
            children: [
              Icon(icon, size: 40, color: AppColors.primaryRed),
              const SizedBox(height: 10),
              Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}