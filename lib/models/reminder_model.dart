class Reminder {
  final int id;
  final String time; // Format "HH:mm:ss"
  final String? dayOfWeek; // e.g., "friday"
  final bool isMenstruating;

  Reminder({
    required this.id,
    required this.time,
    this.dayOfWeek,
    required this.isMenstruating,
  });

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id'],
      time: json['time'],
      dayOfWeek: json['day_of_week'],
      isMenstruating: json['is_menstruating'] == 1, // Handle 1/0 dari DB
    );
  }
}