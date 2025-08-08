// lib/screens/screening_result_screen.dart
import 'package:flutter/material.dart';
import 'package:hemoku/models/screening_session_model.dart';
import 'package:hemoku/screens/screening_screen.dart';
import 'package:hemoku/utils/app_colors.dart';

class ScreeningResultScreen extends StatelessWidget {
  final ScreeningSession result;

  const ScreeningResultScreen({super.key, required this.result});

  // Helper untuk mendapatkan warna berdasarkan level risiko
  Color _getStatusColor(String riskLevel) {
    switch (riskLevel.toLowerCase()) {
      case 'tinggi':
        return AppColors.primaryRed;
      case 'sedang':
        return Colors.orange;
      case 'rendah':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(result.riskLevel);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(), // Pendorong ke tengah
              const Text(
                'Hasil kamu adalah ....',
                style: TextStyle(color: AppColors.primaryRed, fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'Ini bukan pertanyaan medis!!',
                style: TextStyle(color: AppColors.primaryRed, fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 40),
              
              // Chip Hasil
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(26),
                  borderRadius: BorderRadius.circular(20)
                ),
                child: Text(
                  result.riskLevel,
                  style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 18)
                ),
              ),
              const SizedBox(height: 20),
              Text(
                result.riskDescription,
                style: const TextStyle(fontSize: 16, color: Colors.black87),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // Kartu Langkah Berikutnya
              Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Langkah Berikutnya:',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        result.nextStep,
                        style: const TextStyle(fontSize: 16, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(), // Pendorong ke tengah

              // Tombol Aksi
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (context) => const ScreeningScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryRed,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                ),
                child: const Text('Ulangi Tes', style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primaryRed),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                ),
                child: const Text('Kembali', style: TextStyle(color: AppColors.primaryRed, fontSize: 18)),
              ),
              const SizedBox(height: 20), // Jarak dari bawah
            ],
          ),
        ),
      ),
    );
  }
}