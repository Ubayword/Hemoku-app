// lib/screens/screening_history_screen.dart
import 'package:flutter/material.dart';
import 'package:hemoku/models/screening_session_model.dart';
import 'package:hemoku/services/api_service.dart';
import 'package:intl/intl.dart'; // <-- Impor package intl
import 'package:hemoku/screens/screening_result_screen.dart';

class ScreeningHistoryScreen extends StatefulWidget {
  const ScreeningHistoryScreen({super.key});

  @override
  State<ScreeningHistoryScreen> createState() => _ScreeningHistoryScreenState();
}

class _ScreeningHistoryScreenState extends State<ScreeningHistoryScreen> {
  late Future<List<ScreeningSession>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _historyFuture = ApiService().getScreeningHistory();
  }

  // Helper untuk mendapatkan warna berdasarkan level risiko
  Color _getStatusColor(String riskLevel) {
    switch (riskLevel.toLowerCase()) {
      case 'tinggi':
        return Colors.red;
      case 'sedang':
        return Colors.orange;
      case 'rendah':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  // Helper untuk format tanggal menjadi lebih mudah dibaca
  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      // Format menjadi "1 Agustus 2025"
      return DateFormat('d MMMM yyyy', 'id_ID').format(date.toLocal());
    } catch (e) {
      return dateString; // Tampilkan string asli jika format salah
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Tes Skrining'),
      ),
      body: FutureBuilder<List<ScreeningSession>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Gagal memuat riwayat: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Anda belum memiliki riwayat tes.'));
          }

          final historyList = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: historyList.length,
            itemBuilder: (context, index) {
              final history = historyList[index];
              final riskColor = _getStatusColor(history.riskLevel);
              final formattedDate = _formatDate(history.createdAt);

              // --- UI BARU UNTUK SETIAP ITEM RIWAYAT ---
              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: Colors.grey.shade200)
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                  leading: Icon(Icons.description_outlined, color: riskColor, size: 40),
                  title: Text(formattedDate, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Text(history.riskLevel, style: TextStyle(color: riskColor, fontWeight: FontWeight.w500)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                  onTap: () {
                    // Navigasi ke detail riwayat
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ScreeningResultScreen(
                          result: history,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}