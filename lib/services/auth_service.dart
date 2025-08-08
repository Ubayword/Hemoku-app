// lib/services/auth_service.dart
import 'package:flutter/material.dart';
import 'package:hemoku/models/user_model.dart';
import 'package:hemoku/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  AuthService._privateConstructor();
  static final AuthService instance = AuthService._privateConstructor();

  UserModel? currentUser;
  final ApiService _apiService = ApiService();

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  // --- FUNGSI UTAMA YANG DIPERBARUI ---
  // Memverifikasi status login dengan mencoba mengambil profil
  Future<bool> verifyLoginStatus() async {
    final token = await getToken();
    if (token == null) {
      return false; // Jika tidak ada token, sudah pasti belum login
    }

    try {
      // Coba ambil profil pengguna dari API
      final userProfileData = await _apiService.getUserProfile();
      // Jika berhasil, simpan data pengguna dan kembalikan true
      currentUser = UserModel.fromJson(userProfileData);
      return true;
    } catch (e) {
      // Jika gagal (tidak ada internet, token expired, dll), hapus token lama
      await logout(); // Hapus token yang tidak valid
      return false;
    }
  }

  Future<UserModel?> fetchAndSetCurrentUser() async {
    // Fungsi ini bisa tetap ada jika diperlukan di tempat lain,
    // tapi logika utamanya kini ada di verifyLoginStatus
    return await verifyLoginStatus() ? currentUser : null;
  }

  Future<void> logout() async {
    try {
      await _apiService.logout();
    } catch (e) {
      debugPrint("API logout error (diabaikan): $e");
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('access_token');
      currentUser = null;
    }
  }
}