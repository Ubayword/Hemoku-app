// lib/main.dart
import 'package:awesome_notifications/awesome_notifications.dart'; // Impor
import 'package:flutter/material.dart';
import 'package:hemoku/services/notification_controller.dart'; // Impor
import 'screens/splash_screen.dart';
import 'package:intl/date_symbol_data_local.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  // --- INISIALISASI AWESOME NOTIFICATIONS DENGAN CONTROLLER ---
  await AwesomeNotifications().initialize(
    'resource://drawable/res_app_icon',
    [
      NotificationChannel(
        channelKey: 'weekly_channel',
        channelName: 'Weekly Reminders',
        channelDescription: 'Notification channel for weekly reminders',
        importance: NotificationImportance.Max,
      ),
      NotificationChannel(
        channelKey: 'daily_channel',
        channelName: 'Daily Reminders',
        channelDescription: 'Notification channel for daily reminders',
        importance: NotificationImportance.Max,
      ),
    ],
  );
  
  // Atur listener untuk semua aksi notifikasi
  AwesomeNotifications().setListeners(
    onActionReceivedMethod: NotificationController.onActionReceivedMethod,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'HemoKu App',
      theme: ThemeData(primarySwatch: Colors.red),
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}