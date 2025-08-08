// lib/screens/screening_screen.dart
import 'package:flutter/material.dart';
import 'package:hemoku/models/screening_question.dart';
import 'package:hemoku/models/screening_session_model.dart';
import 'package:hemoku/screens/screening_result_screen.dart';
import 'package:hemoku/services/api_service.dart';
import 'package:hemoku/utils/app_colors.dart';
import 'package:hemoku/widgets/primary_button.dart';

class ScreeningScreen extends StatefulWidget {
  const ScreeningScreen({super.key});

  @override
  State<ScreeningScreen> createState() => _ScreeningScreenState();
}

class _ScreeningScreenState extends State<ScreeningScreen> {
  late Future<List<ScreeningQuestion>> _questionsFuture;
  List<ScreeningQuestion> _questions = [];
  final Map<int, String> _answers = {}; // Menyimpan jawaban: {questionId: 'ya'/'tidak'}
  int _currentIndex = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _questionsFuture = ApiService().getScreeningQuestions();
  }

  void _answerQuestion(int questionId, bool isYes) {
    setState(() {
      _answers[questionId] = isYes ? 'ya' : 'tidak';
      if (_currentIndex < _questions.length - 1) {
        _currentIndex++;
      } else {
        // Pertanyaan terakhir, siap untuk submit
      }
    });
  }

  void _submitAnswers() async {
    setState(() { _isLoading = true; });
    try {
      final List<Map<String, dynamic>> answerPayload = _answers.entries.map((entry) {
        return {'question_id': entry.key, 'answer': entry.value};
      }).toList();

      final ScreeningSession result = await ApiService().submitScreeningAnswers(answerPayload);

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => ScreeningResultScreen(result: result)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: FutureBuilder<List<ScreeningQuestion>>(
        future: _questionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('Gagal memuat pertanyaan: ${snapshot.error}'));
          }

          _questions = snapshot.data!;
          final isLastQuestion = _currentIndex == _questions.length - 1;
          final currentQuestion = _questions[_currentIndex];

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              children: [
                const Text('Skrining Mandiri!', style: TextStyle(color: AppColors.primaryRed, fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                // UI Pertanyaan di sini
                Container(
                  padding: const EdgeInsets.all(25),
                  child: Column(
                    children: [
                      Text(currentQuestion.question, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                      const SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton(
                            onPressed: () => _answerQuestion(currentQuestion.id, true),
                            child: const Text('Ya'),
                          ),
                          OutlinedButton(
                            onPressed: () => _answerQuestion(currentQuestion.id, false),
                            child: const Text('Tidak'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (isLastQuestion && _answers.length == _questions.length)
                  PrimaryButton(
                    text: _isLoading ? 'Mengirim...' : 'Lihat Hasil',
                    onPressed: _isLoading ? () {} : _submitAnswers,
                  ),
                const SizedBox(height: 20),
                Text('${_currentIndex + 1}/${_questions.length}', style: const TextStyle(color: Colors.grey, fontSize: 16)),
              ],
            ),
          );
        },
      ),
    );
  }
}