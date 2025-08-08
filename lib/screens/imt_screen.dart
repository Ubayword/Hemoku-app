// lib/screens/imt_screen.dart

// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:hemoku/widgets/primary_button.dart';
import 'dart:math';
import 'package:hemoku/utils/global_keys.dart';

class IMTScreen extends StatefulWidget {
  const IMTScreen({super.key});

  @override
  State<IMTScreen> createState() => _IMTScreenState();
}

class _IMTScreenState extends State<IMTScreen> {
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  // State untuk menyimpan hasil
  double? _bmiResult;
  String? _bmiStatus;
  String? _bmiRecommendation;
  Color? _bmiStatusColor;

  void _navigateToHome() {
    mainPageKey.currentState?.changeTab(0);
  }

  void _calculateBmi() {
    final height = double.tryParse(_heightController.text);
    final weight = double.tryParse(_weightController.text);

    // Validasi input
    if (height == null || weight == null || height <= 0 || weight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan tinggi dan berat badan yang valid.')),
      );
      return;
    }

    // Rumus IMT: berat (kg) / (tinggi (m))^2
    final heightInMeters = height / 100;
    final bmi = weight / pow(heightInMeters, 2);

    setState(() {
      _bmiResult = bmi;
      
      // Logika Penentuan Status berdasarkan nilai IMT
      if (bmi < 18.5) {
        _bmiStatus = 'Berat Badan Kurang';
        _bmiStatusColor = Colors.blue;
        _bmiRecommendation = 'Fokus pada makanan padat nutrisi. Menambahkan lemak sehat dan protein dapat membantu.';
      } else if (bmi >= 18.5 && bmi < 25) {
        _bmiStatus = 'Berat Badan Sehat';
        _bmiStatusColor = Colors.green;
        _bmiRecommendation = 'Kamu hebat! Pertahankan pola makan seimbang dengan banyak buah, sayur, dan makanan kaya zat besi.';
      } else { // IMT >= 25
        _bmiStatus = 'Berat Badan Obesitas';
        _bmiStatusColor = Colors.red;
        _bmiRecommendation = 'Sebaiknya bicarakan dengan dokter atau ahli gizi untuk membuat rencana yang mendukung dan sehat untukmu.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        _navigateToHome();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _navigateToHome,
          ),
          title: const Text('Indeks Masa Tubuh (IMT)'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Masukan Tinggi dan Berat Badan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              TextField(
                controller: _heightController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Tinggi', suffixText: 'cm'),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _weightController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Berat', suffixText: 'kg'),
              ),
              const SizedBox(height: 30),
              PrimaryButton(text: 'Hitung IMT', onPressed: _calculateBmi),
              if (_bmiResult != null) _buildResultSection(),
              const SizedBox(height: 30),
              const Text('Apa itu IMT?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text(
                'IMT adalah ukuran yang digunakan untuk menilai apakah berat badan seseorang sudah sesuai dengan tinggi badannya...',
                style: TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget terpisah untuk menampilkan bagian hasil
  Widget _buildResultSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 30.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Hasilmu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Center(
            child: Text(
              _bmiResult!.toStringAsFixed(1), // Tampilkan 1 angka di belakang koma
              style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: _bmiStatusColor),
            ),
          ),
          Center(
            child: Text(
              _bmiStatus!,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _bmiStatusColor),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: _bmiStatusColor!.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rekomendasi:',
                  style: TextStyle(fontWeight: FontWeight.bold, color: _bmiStatusColor),
                ),
                const SizedBox(height: 5),
                Text(_bmiRecommendation!, style: const TextStyle(color: Colors.black87)),
              ],
            ),
          )
        ],
      ),
    );
  }
}