// lib/screens/alarm_screen.dart

import 'package:flutter/material.dart';
import 'package:hemoku/services/api_service.dart';
import 'package:hemoku/services/awesome_notification_service.dart';
import 'package:hemoku/services/auth_service.dart';
import 'package:hemoku/utils/app_colors.dart';
import 'package:hemoku/utils/global_keys.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AlarmScreen extends StatefulWidget {
  const AlarmScreen({super.key});

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  final AwesomeNotificationService _notificationService = AwesomeNotificationService();
  final ApiService _apiService = ApiService();

  bool _isLoading = true;
  bool _isAlarmOn = false;
  bool _isHaid = false;
  DateTime? _haidStartTime;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _notificationService.init();
    _loadSettings();
  }

  void _navigateToHome() {
    mainPageKey.currentState?.changeTab(0);
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isAlarmOn = prefs.getBool('isAlarmOn') ?? false;
      _isHaid = prefs.getBool('isHaid') ?? false;
      final startTimeString = prefs.getString('haidStartTime');
      if (startTimeString != null) {
        _haidStartTime = DateTime.parse(startTimeString);
      }
      _isLoading = false;
    });

    try {
      final reminders = await _apiService.getReminders();
      if (reminders.isNotEmpty) {
        final serverIsHaid = reminders.first.isMenstruating;
        if (_isHaid != serverIsHaid) {
          setState(() { _isHaid = serverIsHaid; });
          await _saveSettingsLocally();
        }
      }
    } catch (e) {
      debugPrint("Gagal sinkronisasi status haid: $e");
    }
  }

  // Perbarui fungsi ini untuk menyimpan waktu mulai haid
  Future<void> _saveSettingsLocally() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isAlarmOn', _isAlarmOn);
    await prefs.setBool('isHaid', _isHaid);
    if (_haidStartTime != null) {
      await prefs.setString('haidStartTime', _haidStartTime!.toIso8601String());
    } else {
      await prefs.remove('haidStartTime');
    }
  }

   void _onAlarmChanged(bool value) async {
    final String? userGender = AuthService.instance.currentUser?.gender;
    if (value) {
      bool permissionsGranted = await _requestAllPermissions();
      if (!permissionsGranted && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Izin alarm dan baterai diperlukan.')));
        return;
      }
    }

    bool finalIsHaid = (userGender == 'female') ? _isHaid : false;

    setState(() { _isAlarmOn = value; _isHaid = finalIsHaid; });
    await _saveSettingsLocally(); // Simpan ke lokal
    _scheduleLocalNotifications(); // Jadwalkan notifikasi berdasarkan data lokal
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pengaturan alarm disimpan secara lokal.')));
    }
  }


  // --- FUNGSI 'onHaidChanged' YANG LENGKAP ---
   void _onHaidChanged(bool value) async {
  if (_isAlarmOn) {
      await _syncAndScheduleNotifications(isAlarmOn: _isAlarmOn, isHaid: value);
    }
  }

   Future<void> _syncAndScheduleNotifications({required bool isAlarmOn, required bool isHaid}) async {
    if (!mounted) return;
    setState(() { _isSyncing = true; });

    try {
      if (isAlarmOn) {
        // Tentukan nama hari untuk 7 hari dari sekarang
        String? dayOfWeekToSend;
        if (!isHaid) {
          final nextWeekDay = DateTime.now().add(const Duration(days: 7)).weekday;
          // Konversi nomor hari (1=Senin, 7=Minggu) ke nama hari bahasa Inggris
          const weekdays = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];
          dayOfWeekToSend = weekdays[nextWeekDay - 1];
        }
        
        await _apiService.setReminder(
          time: '08:00:00',
          dayOfWeek: dayOfWeekToSend, // Kirim nama hari yang dinamis
          isMenstruating: isHaid,
        );

        if (isHaid) {
          await _notificationService.scheduleDailyNotification();
        } else {
          await _notificationService.scheduleWeeklyNotification();
        }
      } else {
        await _notificationService.cancelAllNotifications();
        // TODO: Panggil API untuk hapus reminder di server
      }
      
      if (mounted) {
        setState(() {
          _isAlarmOn = isAlarmOn;
          _isHaid = isHaid;
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pengaturan alarm berhasil disimpan!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() { _isSyncing = false; });
      }
    }
  }

  void _scheduleLocalNotifications() {
    if (!_isAlarmOn) {
      _notificationService.cancelAllNotifications();
      return;
    }
    if (_isHaid) {
      _notificationService.scheduleDailyNotification();
    } else {
      _notificationService.scheduleWeeklyNotification();
    }
  }

  Future<bool> _requestAllPermissions() async {
    var notificationStatus = await Permission.notification.request();
    var alarmStatus = await Permission.scheduleExactAlarm.request();
    return notificationStatus.isGranted && alarmStatus.isGranted;
  }

  @override
  Widget build(BuildContext context) {
    final String? userGender = AuthService.instance.currentUser?.gender;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        _navigateToHome();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Alarm Pengingat Minum Tablet FE')),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    _buildAlarmCard(userGender),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildAlarmCard(String? gender) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Alarm Pengingat', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Switch(
                  value: _isAlarmOn,
                  onChanged: _onAlarmChanged,
                  activeColor: AppColors.primaryRed,
                ),
              ],
            ),
            const Divider(height: 30),
            Text(
              _isHaid ? '1x Sehari' : '1x Seminggu',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primaryRed),
            ),
            const SizedBox(height: 5),
            Text(_isHaid ? 'Setiap hari, 08:00' : 'Minggu depan jam, 08:00'),
            const SizedBox(height: 20),
            if (gender == 'female') _buildHaidToggle(),
          ],
        ),
      ),
    );
  }

Widget _buildHaidToggle() {
    return Column( // <-- Ubah dari Container ke Column agar bisa menampung teks peringatan
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          decoration: BoxDecoration(
            color: _isHaid ? AppColors.primaryRed.withAlpha(25) : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Saya Sedang Haid', style: TextStyle(fontWeight: FontWeight.bold)),
              _isSyncing
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Switch(
                      value: _isHaid,
                      onChanged: _isAlarmOn ? _onHaidChanged : null, // <-- Hanya aktif jika alarm ON
                      activeColor: AppColors.primaryRed,
                    ),
            ],
          ),
        ),
        // --- PENAMBAHAN TEKS PENJELASAN DI SINI ---
        if (_isHaid) // Hanya tampilkan jika status Haid ON
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              'Status Haid aktif selama 7 hari. Selama periode ini, pengingat akan aktif setiap hari dan status tidak dapat diubah.',
              style: TextStyle(color: AppColors.primaryRed.withValues(alpha: 0.8), fontSize: 13, fontStyle: FontStyle.italic),
            ),
          )
        else
          const Padding(
            padding: EdgeInsets.only(top: 8.0),
            child: Text(
              'Status Haid akan mengaktifkan pengingat harian selama 7 hari.',
              style: TextStyle(color: Colors.black54, fontSize: 13),
            ),
          ),
        // ------------------------------------------
      ],
    );
  }
}