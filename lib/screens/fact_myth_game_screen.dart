// lib/screens/fact_myth_game_screen.dart (LENGKAP & DINAMIS)

import 'package:flutter/material.dart';
import 'package:hemoku/models/fact_myth_question_model.dart';
import 'package:hemoku/services/api_service.dart';
import 'package:hemoku/utils/app_colors.dart';

class FactMythGameScreen extends StatefulWidget {
  const FactMythGameScreen({super.key});

  @override
  State<FactMythGameScreen> createState() => _FactMythGameScreenState();
}

class _FactMythGameScreenState extends State<FactMythGameScreen> {
  late Future<List<FactMythQuestion>> _questionsFuture;
  List<FactMythQuestion> _questions = [];
  int _currentIndex = 0;
  bool _showAnswer = false;
  bool? _isCorrect;

  @override
  void initState() {
    super.initState();
    _questionsFuture = ApiService().getFactMythQuestions();
  }

  void _answer(bool choseFact) {
    if (_questions.isEmpty) return;
    setState(() {
      _isCorrect = choseFact == _questions[_currentIndex].isFact;
      _showAnswer = true;
    });
  }

  void _nextQuestion() {
    setState(() {
      if (_currentIndex < _questions.length - 1) {
        _currentIndex++;
        _showAnswer = false;
        _isCorrect = null;
      } else {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCF3F3),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryRed),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: FutureBuilder<List<FactMythQuestion>>(
        future: _questionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('Gagal memuat game: ${snapshot.error ?? 'Tidak ada pertanyaan'}'));
          }

          _questions = snapshot.data!;
          return _buildGameView();
        },
      ),
    );
  }

  Widget _buildGameView() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          const Text('Fakta / Mitos', style: TextStyle(color: AppColors.primaryRed, fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text('Jawab beberapa pertanyaan untuk faktanya', style: TextStyle(color: Colors.grey, fontSize: 16)),
          const SizedBox(height: 10),
          const Text('Ini bukan pertanyaan medis!!', style: TextStyle(color: AppColors.primaryRed, fontStyle: FontStyle.italic)),
          const SizedBox(height: 40),
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _showAnswer ? _buildAnswerView() : _buildQuestionView(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionView() {
    final currentQuestion = _questions[_currentIndex];
    return Container(
      key: ValueKey('question_$_currentIndex'),
      padding: const EdgeInsets.all(25),
      child: Column(
        children: [
          const Icon(Icons.question_mark_rounded, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          Text(currentQuestion.question, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () => _answer(true), // Memilih "Fakta"
                child: const Text('Fakta'),
              ),
              OutlinedButton(
                onPressed: () => _answer(false), // Memilih "Mitos"
                child: const Text('Mitos'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerView() {
    final currentQuestion = _questions[_currentIndex];
    return InkWell(
      onTap: _nextQuestion,
      key: ValueKey('answer_$_currentIndex'),
      child: Container(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            Icon(
              _isCorrect! ? Icons.sentiment_very_satisfied : Icons.sentiment_very_dissatisfied,
              size: 80,
              color: _isCorrect! ? Colors.green : Colors.red,
            ),
            const SizedBox(height: 20),
            Text(
              _isCorrect! ? 'Betul' : 'Salah',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _isCorrect! ? Colors.green : Colors.red),
            ),
            const SizedBox(height: 10),
            Text(currentQuestion.explanation, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            const SizedBox(height: 30),
            const Text('Ketuk untuk Lanjut', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}