// lib/models/reminder_log_model.dart

class ReminderLog {
  final DateTime date;
  final bool isTaken;

  ReminderLog({required this.date, required this.isTaken});

  factory ReminderLog.fromJson(Map<String, dynamic> json) {
    return ReminderLog(
      date: DateTime.parse(json['date']),
      // --- PERBAIKAN DI SINI ---
      // Ubah angka 1/0 menjadi true/false
      isTaken: json['is_taken'] == 1, 
    );
  }
}