// lib/services/api_service.dart (REVISI FINAL DENGAN URL BARU)

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:hemoku/models/comment_model.dart';
import 'package:hemoku/models/educational_content_model.dart';
import 'package:hemoku/models/fact_myth_question_model.dart';
import 'package:hemoku/models/reminder_log_model.dart';
import 'package:hemoku/models/reminder_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hemoku/models/post_model.dart';
import 'package:hemoku/models/screening_question.dart';
import 'package:hemoku/models/screening_session_model.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        // --- INI ADALAH PERBAIKANNYA ---
        baseUrl: 'http://148.230.97.120/hemoku/api', // URL Server Baru
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 10),
        validateStatus: (status) {
          // Anggap semua status code 2xx sebagai sukses
          return status != null && status >= 200 && status < 300;
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('access_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          options.headers['Accept'] = 'application/json';
          return handler.next(options);
        },
      ),
    );
  }

    // --- FUNGSI AUTENTIKASI ---
  
  // PERBARUI FUNGSI LOGIN
   Future<Map<String, dynamic>> login({
    String? email, 
    String? phoneNumber, 
    required String password
  }) async {
    // Siapkan data dasar
    final Map<String, dynamic> data = {
      'password': password,
    };
    
    // Tambahkan email ATAU nomor telepon, bukan keduanya
    if (email != null && email.isNotEmpty) {
      data['email'] = email;
    } else if (phoneNumber != null && phoneNumber.isNotEmpty) {
      // Pastikan backend menerima key 'phone_number' untuk login
      data['phone_number'] = phoneNumber;
    }

    try {
      final response = await _dio.post('/auth/login', data: data);
      return response.data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Kredensial salah. Periksa kembali email/telepon dan kata sandi Anda.');
      }
      throw Exception(e.response?.data['message'] ?? 'Terjadi kesalahan jaringan.');
    }
  }

  // PERBARUI FUNGSI REGISTER
  Future<void> register({
    required String fullname,
    required String gender,
    required String password,
    required String passwordConfirmation,
    String? email,
    String? phoneNumber,
    String? birthDate,
  }) async {
    final Map<String, dynamic> data = {
      'fullname': fullname,
      'gender': gender.toLowerCase() == 'perempuan' ? 'female' : 'male',
      'password': password,
      'password_confirmation': passwordConfirmation,
      'birth_date': birthDate,
    };

    if (email != null && email.isNotEmpty) {
      data['email'] = email;
    }
    if (phoneNumber != null && phoneNumber.isNotEmpty) {
      data['phone_number'] = phoneNumber;
    }
    
    try {
      // Sekarang panggilan ini akan dianggap sukses jika statusnya 201
      await _dio.post('/auth/register', data: data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        final errors = e.response?.data['errors'] as Map<String, dynamic>?;
        if (errors != null) {
          if (errors.containsKey('email')) {
            throw Exception('Email ini sudah terdaftar.');
          }
          if (errors.containsKey('phone_number')) {
            throw Exception('Nomor telepon ini sudah terdaftar.');
          }
        }
      }
      throw Exception(e.response?.data['message'] ?? 'Gagal mendaftar.');
    }
  }
  
  // ... (sisa fungsi tidak berubah)
  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } catch (e) {
      debugPrint('API logout error (diabaikan): $e');
    }
  }

  Future<List<Post>> getFeedPosts() async {
    final response = await _dio.get('/feed/posts');
    final List<dynamic> data = response.data;
    return data.map((json) => Post.fromJson(json)).toList();
  }

  // 1. Kirim OTP
  Future<void> sendForgotPasswordOtp({required String email}) async {
    try {
      await _dio.post('/auth/forgot-password/send-otp', data: {'email': email});
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal mengirim OTP.');
    }
  }

  // 2. Verifikasi OTP (Asumsi API mengembalikan reset_token)
  Future<String> verifyOtp({required String email, required String otp}) async {
    try {
      final response = await _dio.post('/auth/forgot-password/verify-otp', data: {
        'email': email,
        'otp': otp,
      });
      // Dokumen API tidak menyebutkan ini, tapi umumnya API akan memberikan token reset
      // Kita asumsikan token ada di dalam 'reset_token' pada respons
      if (response.data.containsKey('reset_token')) {
        return response.data['reset_token'];
      }
      // Jika tidak ada token, kita anggap verifikasi saja sudah cukup (tergantung implementasi backend)
      return "verified"; 
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'OTP tidak valid.');
    }
  }

  // 3. Reset Kata Sandi
  Future<void> resetPassword({
    required String email,
    required String resetToken, // Token dari langkah 2
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      await _dio.post('/auth/forgot-password/reset', data: {
        'email': email, // Backend mungkin memerlukan email lagi
        'reset_token': resetToken,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal mereset kata sandi.');
    }
  }

   // --- FUNGSI BARU UNTUK MEMERIKSA TOKEN ---
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    // Jika token ada (tidak null), berarti sudah login
    return prefs.getString('access_token') != null;
  }

   Future<Map<String, dynamic>> getUserProfile() async {
    try {
      final response = await _dio.get('/user/profile');
      return response.data;
    } on DioException catch (e) {
      throw Exception('Gagal memuat profil: ${e.response?.data['message']}');
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    try {
      await _dio.post(
        '/auth/change-password',
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
          'new_password_confirmation': newPasswordConfirmation,
        },
      );
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal mengubah kata sandi.');
    }
  }

  // --- FUNGSI BARU UNTUK HAPUS AKUN ---
  Future<void> deleteAccount() async {
    try {
      // Mengirim permintaan DELETE ke endpoint
      await _dio.delete('/auth/delete-account');
    } on DioException catch (e) {
      // Memberikan pesan error yang lebih spesifik jika ada dari server
      throw Exception('Gagal menghapus akun: ${e.response?.data['message']}');
    }
  }

  Future<List<ScreeningQuestion>> getScreeningQuestions() async {
    try {
      final response = await _dio.get('/screening-questions');
      final List<dynamic> data = response.data;
      return data.map((json) => ScreeningQuestion.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception('Gagal memuat pertanyaan: ${e.message}');
    }
  }

  Future<ScreeningSession> submitScreeningAnswers(List<Map<String, dynamic>> answers) async {
    try {
      final response = await _dio.post('/screening-answers', data: answers);
      return ScreeningSession.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Gagal mengirim jawaban: ${e.response?.data['message']}');
    }
  }

  Future<List<EducationalContent>> getEducationalContents() async {
    try {
      final response = await _dio.get('/educational-contents');
      final List<dynamic> data = response.data;
      return data.map((json) => EducationalContent.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception('Gagal memuat konten edukasi: ${e.message}');
    }
  }

  // Mengambil riwayat log dari server
  Future<List<ReminderLog>> getReminderLogs() async {
    try {
      final response = await _dio.get('/reminder-logs');
      final List<dynamic> data = response.data;
      return data.map((json) => ReminderLog.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception('Gagal memuat riwayat kalender: ${e.message}');
    }
  }

  // Mengirim log baru ke server
  Future<void> addReminderLog({required DateTime date, required bool isTaken}) async {
    try {
      // Format tanggal kembali ke string YYYY-MM-DD untuk API
      final dateString = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      await _dio.post('/reminder-logs', data: {
        'date': dateString,
        'is_taken': isTaken,
        'is_menstruating': false, // Untuk sementara, bisa dikembangkan nanti
      });
    } on DioException catch (e) {
      // Jika log sudah ada (status 200), anggap berhasil
      if (e.response?.statusCode == 200) {
        return;
      }
      throw Exception('Gagal menyimpan log: ${e.response?.data['message']}');
    }
  }

   Future<List<FactMythQuestion>> getFactMythQuestions() async {
    try {
      final response = await _dio.get('/fact-myths');
      // Respons untuk fakta/mitos dibungkus dalam 'data'
      final List<dynamic> data = response.data['data']; 
      return data.map((json) => FactMythQuestion.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception('Gagal memuat pertanyaan Fakta/Mitos: ${e.message}');
    }
  }

   // --- FUNGSI BARU UNTUK MEMBUAT POSTINGAN ---
  Future<void> createPost({required String content}) async {
    try {
      // API mengharapkan body dengan key 'content'
      await _dio.post('/feed/posts', data: {'content': content});
    } on DioException catch (e) {
      // Memberikan pesan error yang lebih spesifik jika ada dari server
      throw Exception(e.response?.data['message'] ?? 'Gagal membuat postingan.');
    }
  }

   // Memberi 'like' pada sebuah postingan
  Future<void> likePost(int postId) async {
    try {
      // Mengirim request POST ke endpoint dinamis
      await _dio.post('/feed/posts/$postId/likes');
    } on DioException catch (e) {
      throw Exception('Gagal memberi suka: ${e.response?.data['message']}');
    }
  }

  // Membatalkan 'like' pada sebuah postingan
  Future<void> unlikePost(int postId) async {
    try {
      // Mengirim request DELETE ke endpoint dinamis
      await _dio.delete('/feed/posts/$postId/likes');
    } on DioException catch (e) {
      throw Exception('Gagal membatalkan suka: ${e.response?.data['message']}');
    }
  }

   // Mengambil daftar komentar untuk sebuah post
  Future<List<Comment>> getComments(int postId) async {
    try {
      final response = await _dio.get('/feed/posts/$postId/comments');
      // --- PERBAIKAN DI SINI ---
      final List<dynamic> data = response.data; // Hapus ['data']
      return data.map((json) => Comment.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception('Gagal memuat komentar: ${e.response?.data['message']}');
    }
  }

  // Mengirim komentar baru
  Future<void> addComment(int postId, String content) async {
    try {
      await _dio.post('/feed/posts/$postId/comments', data: {'content': content});
    } on DioException catch (e) {
      throw Exception('Gagal mengirim komentar: ${e.response?.data['message']}');
    }
  }

  // --- FUNGSI BARU UNTUK HAPUS POSTINGAN ---
  Future<void> deletePost(int postId) async {
    try {
      await _dio.delete('/feed/posts/$postId');
    } on DioException catch (e) {
      throw Exception('Gagal menghapus postingan: ${e.response?.data['message']}');
    }
  }

   Future<void> deleteComment(int commentId) async {
    try {
      await _dio.delete('/feed/comments/$commentId');
    } on DioException catch (e) {
      throw Exception('Gagal menghapus komentar: ${e.response?.data['message']}');
    }
  }

   Future<List<Reminder>> getReminders() async {
    try {
      final response = await _dio.get('/reminders');
      final List<dynamic> data = response.data;
      return data.map((json) => Reminder.fromJson(json)).toList();
    } on DioException {
      return [];
    }
  }

  Future<void> setReminder({
    required String time,
    String? dayOfWeek,
    required bool isMenstruating,
  }) async {
    try {
      await _dio.post('/reminders', data: {
        'time': time,
        'day_of_week': dayOfWeek,
        'is_menstruating': isMenstruating,
      });
    } on DioException catch (e) {
      throw Exception('Gagal menyimpan pengaturan alarm: ${e.response?.data['message']}');
    }
  }

  // Sekarang hanya untuk sinkronisasi status haid
  Future<void> syncMenstruationStatus({required bool isMenstruating}) async {
    try {
      // API Anda menggunakan POST /reminders untuk membuat atau update
      await _dio.post('/reminders', data: {
        'time': '08:00:00', // Kirim waktu default
        'is_menstruating': isMenstruating,
      });
    } on DioException catch (e) {
      throw Exception('Gagal sinkronisasi status haid: ${e.response?.data['message']}');
    }
  }

  Future<List<ScreeningSession>> getScreeningHistory() async {
    try {
      final response = await _dio.get('/screening-sessions');
      // Respons untuk riwayat adalah list langsung
      final List<dynamic> data = response.data; 
      return data.map((json) => ScreeningSession.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception('Gagal memuat riwayat skrining: ${e.message}');
    }
  }
}