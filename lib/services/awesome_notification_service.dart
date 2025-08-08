// lib/services/awesome_notification_service.dart
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';

class AwesomeNotificationService {
  Future<void> init() async {
    await AwesomeNotifications().initialize(
      'resource://drawable/res_app_icon',
      [
        NotificationChannel(
          channelKey: 'weekly_channel',
          channelName: 'Weekly Reminders',
          channelDescription: 'Notification channel for weekly reminders',
          defaultColor: const Color(0xFFC5222A),
          ledColor: Colors.white,
          importance: NotificationImportance.Max,
          channelShowBadge: true,
        ),
        NotificationChannel(
          channelKey: 'daily_channel',
          channelName: 'Daily Reminders',
          channelDescription: 'Notification channel for daily reminders',
          defaultColor: const Color(0xFFC5222A),
          ledColor: Colors.white,
          importance: NotificationImportance.Max,
          channelShowBadge: true,
        ),
      ],
    );
    await AwesomeNotifications().isNotificationAllowed().then((isAllowed) {
      if (!isAllowed) {
        AwesomeNotifications().requestPermissionToSendNotifications();
      }
    });
  }

  // --- FUNGSI YANG DIPERBARUI ---
 Future<void> scheduleWeeklyNotification() async {
    await cancelAllNotifications();
    
    // Hitung tanggal 7 hari dari sekarang, pada jam 8 pagi
    final DateTime now = DateTime.now();
    final DateTime scheduledDate = now.add(const Duration(days: 7));
    
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 10,
        channelKey: 'weekly_channel',
        title: 'Pengingat Minum Tablet FE',
        body: 'Jangan lupa minum tablet penambah darahmu hari ini ya!',
      ),
      schedule: NotificationCalendar(
        // Jadwalkan pada hari yang sama dengan 7 hari dari sekarang
        weekday: scheduledDate.weekday, 
        hour: 8,
        minute: 0,
        second: 0,
        repeats: true, // Akan berulang setiap minggu pada hari tersebut
      ),
    );
  }
  
 Future<void> scheduleDailyNotification() async {
    await cancelAllNotifications();
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 11,
        channelKey: 'daily_channel',
        title: 'Pengingat Minum Tablet FE (Haid)',
        body: 'Apakah kamu masih haid hari ini?',
        payload: {'navigate': 'calendar'},
      ),
      actionButtons: [
        NotificationActionButton(key: 'HAID_NO', label: 'Tidak, Sudah Selesai'),
        NotificationActionButton(key: 'HAID_YES', label: 'Ya, Masih'),
      ],
      schedule: NotificationCalendar(
        hour: 8,
        minute: 0,
        second: 0,
        repeats: true, // Akan terus berulang setiap hari
      ),
    );
  }
  
  Future<void> createTestNotification() async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 99,
        channelKey: 'weekly_channel',
        title: '🔔 Tes Notifikasi 🔔',
        body: 'Jika Anda melihat ini, notifikasi berfungsi dengan baik!',
      ),
      schedule: NotificationInterval(
        interval: Duration(seconds: 10),
        repeats: false,
      ),
    );
  }

  Future<void> cancelAllNotifications() async {
    await AwesomeNotifications().cancelAll();
  }
}