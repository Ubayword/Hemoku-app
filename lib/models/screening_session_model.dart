// lib/models/screening_session_model.dart
class ScreeningSession {
  final int id;
  final int score;
  final String riskLevel;
  final String riskDescription;
  final String nextStep;
  final String createdAt;

  ScreeningSession({
    required this.id,
    required this.score,
    required this.riskLevel,
    required this.riskDescription,
    required this.nextStep,
    required this.createdAt,
  });

  factory ScreeningSession.fromJson(Map<String, dynamic> json) {
    return ScreeningSession(
      id: json['id'],
      score: json['score'],
      riskLevel: json['risk_level'],
      riskDescription: json['risk_description'],
      nextStep: json['next_step'],
      createdAt: json['created_at'] ?? '',
    );
  }
}