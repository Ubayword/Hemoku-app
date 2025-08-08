// lib/models/fact_myth_question_model.dart

class FactMythQuestion {
  final int id;
  final String question;
  final bool isFact; // Di API namanya 'is_fact' (boolean)
  final String explanation;
  final String correctLabel; // Di API namanya 'correct_label' ('Fakta' atau 'Mitos')

  FactMythQuestion({
    required this.id,
    required this.question,
    required this.isFact,
    required this.explanation,
    required this.correctLabel,
  });

  factory FactMythQuestion.fromJson(Map<String, dynamic> json) {
    return FactMythQuestion(
      id: json['id'],
      question: json['question'],
      // --- PERBAIKAN DI SINI ---
      // Ubah angka 1/0 dari API menjadi true/false
      isFact: json['is_fact'] == 1,
      explanation: json['explanation'],
      correctLabel: json['correct_label'],
    );
  }
}