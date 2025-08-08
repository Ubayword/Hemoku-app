// lib/services/notification_controller.dart
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:hemoku/main.dart'; // Impor untuk mengakses navigatorKey
import 'package:hemoku/screens/consistency_calendar_screen.dart';
import 'package:hemoku/services/api_service.dart';
import 'package:hemoku/services/awesome_notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationController {
  @pragma("vm:entry-point")
  static Future <void> onActionReceivedMethod(ReceivedAction receivedAction) async {
    final notificationService = AwesomeNotificationService();
    final apiService = ApiService();
    final prefs = await SharedPreferences.getInstance();

    // Aksi saat tombol "Tidak, Sudah Selesai" ditekan
    if (receivedAction.buttonKeyPressed == 'HAID_NO') {
      debugPrint('Tombol "Tidak, Sudah Selesai" ditekan.');
      await prefs.setBool('isHaid', false);
      await apiService.setReminder(time: '08:00:00', isMenstruating: false);
      await notificationService.scheduleWeeklyNotification();
    }
    
    // Aksi saat tombol "Ya, Masih" ditekan (Check-in harian)
    if (receivedAction.buttonKeyPressed == 'HAID_YES') {
      debugPrint('Tombol "Ya, Masih" ditekan.');
      await prefs.setBool('isHaid', true);
      // "Hit" server lagi untuk melanjutkan mode harian
      await apiService.setReminder(time: '08:00:00', isMenstruating: true);
      // Jadwalkan notifikasi interaktif yang sama untuk besok
      await notificationService.scheduleDailyNotification();
    }

    // Aksi saat notifikasi (bukan tombol) ditekan
    if (receivedAction.payload?['navigate'] == 'calendar') {
      if (navigatorKey.currentState != null) {
        navigatorKey.currentState!.push(
          MaterialPageRoute(builder: (context) => const ConsistencyCalendarScreen()),
        );
      }
    }
  }
}