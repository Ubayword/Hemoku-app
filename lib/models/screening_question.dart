// lib/models/screening_question.dart
class ScreeningQuestion {
  final int id;
  final String question;
  final int weight;

  ScreeningQuestion({
    required this.id,
    required this.question,
    required this.weight,
  });

  factory ScreeningQuestion.fromJson(Map<String, dynamic> json) {
    return ScreeningQuestion(
      id: json['id'],
      question: json['question'],
      weight: json['weight'],
    );
  }
}