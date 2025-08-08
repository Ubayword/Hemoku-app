// lib/screens/consistency_calendar_screen.dart (LENGKAP & DINAMIS)

import 'package:flutter/material.dart';
import 'package:hemoku/models/reminder_log_model.dart';
import 'package:hemoku/services/api_service.dart';
import 'package:hemoku/utils/app_colors.dart';
import 'package:table_calendar/table_calendar.dart';

class ConsistencyCalendarScreen extends StatefulWidget {
  const ConsistencyCalendarScreen({super.key});

  @override
  State<ConsistencyCalendarScreen> createState() => _ConsistencyCalendarScreenState();
}

class _ConsistencyCalendarScreenState extends State<ConsistencyCalendarScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<ReminderLog>> _logsFuture;
  Set<DateTime> _markedDates = {};
  bool _hasTakenSupplementToday = false;

  @override
  void initState() {
    super.initState();
    // Panggil API saat halaman pertama kali dibuka
    _logsFuture = _fetchAndSetLogs();
  }

  // Fungsi untuk mengambil data dan mengatur state
  Future<List<ReminderLog>> _fetchAndSetLogs() async {
    final logs = await _apiService.getReminderLogs();
    _markedDates = logs
        .where((log) => log.isTaken)
        .map((log) => DateTime.utc(log.date.year, log.date.month, log.date.day))
        .toSet();
    
    // Cek apakah hari ini sudah ditandai
    _hasTakenSupplementToday = _markedDates.contains(DateTime.utc(DateTime.now().year, DateTime.now().month, DateTime.now().day));
    
    // Panggil setState di sini setelah semua data siap
    if (mounted) {
      setState(() {});
    }
    return logs;
  }

  // Fungsi saat tombol "sudah minum" ditekan
  void _logSupplementTaken() async {
    try {
      await _apiService.addReminderLog(date: DateTime.now(), isTaken: true);
      // Jika berhasil, refresh data di kalender
      setState(() {
        _logsFuture = _fetchAndSetLogs();
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Hebat! Datamu sudah disimpan.')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender Konsistensi'),
      ),
      body: FutureBuilder<List<ReminderLog>>(
        future: _logsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && _markedDates.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError && _markedDates.isEmpty) {
            return Center(child: Text('Gagal memuat data: ${snapshot.error}'));
          }

          // UI akan selalu dibangun dengan data terakhir yang berhasil diambil
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildSupplementCard(),
                const SizedBox(height: 20),
                _buildCalendar(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSupplementCard() {
    // ... (UI card tidak berubah signifikan, hanya onPressed-nya)
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // ... (Teks tidak berubah)
            if (_hasTakenSupplementToday)
              OutlinedButton(
                onPressed: null, // Tombol non-aktif jika sudah minum
                child: const Text('Keren kamu tidak lupa hari ini!'),
              )
            else
              ElevatedButton(
                onPressed: _logSupplementTaken, // Panggil fungsi untuk menyimpan log
                child: const Text('Tekan jika kamu sudah minum obat'),
              ),
          ],
        ),
      )
    );
  }

  Widget _buildCalendar() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: TableCalendar(
          focusedDay: DateTime.now(),
          firstDay: DateTime.utc(2024, 1, 1),
          lastDay: DateTime.utc(2030, 12, 31),
          headerStyle: const HeaderStyle(formatButtonVisible: false, titleCentered: true),
          // Builder untuk menandai tanggal dari _markedDates
          calendarBuilders: CalendarBuilders(
            markerBuilder: (context, date, events) {
              final isMarked = _markedDates.contains(DateTime.utc(date.year, date.month, date.day));
              if (isMarked) {
                return Positioned(
                  bottom: 1,
                  child: Container(
                    decoration: const BoxDecoration(color: AppColors.primaryRed, shape: BoxShape.circle),
                    width: 8,
                    height: 8,
                  ),
                );
              }
              return null;
            },
          ),
        ),
      ),
    );
  }
}