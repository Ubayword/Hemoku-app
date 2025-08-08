// lib/models/user_model.dart

class HealthProgress {
  final String? lastScreeningDate;
  final String? status;
  final String? suggestion;

  HealthProgress({this.lastScreeningDate, this.status, this.suggestion});

  factory HealthProgress.fromJson(Map<String, dynamic> json) {
    return HealthProgress(
      lastScreeningDate: json['last_screening_date'],
      status: json['status'],
      suggestion: json['suggestion'],
    );
  }
}

class MedicationStatus {
  final String? lastTakenTime;
  final String? consecutiveProgress;
  final String? alarmNotification;

  MedicationStatus({this.lastTakenTime, this.consecutiveProgress, this.alarmNotification});

  factory MedicationStatus.fromJson(Map<String, dynamic> json) {
    return MedicationStatus(
      lastTakenTime: json['last_taken_time'],
      consecutiveProgress: json['consecutive_progress'],
      alarmNotification: json['alarm_notification'],
    );
  }
}

class UserModel {
  final int id;
  final String fullname;
  final String? email;
  final String? gender;
  final String? birthDate;
  final String? phoneNumber;
  // --- JADIKAN PROPERTI INI OPSIONAL (NULLABLE) ---
  final HealthProgress? healthProgress;
  final MedicationStatus? medicationStatus;

  UserModel({
    required this.id,
    required this.fullname,
    this.email,
    this.gender,
    this.birthDate,
    this.phoneNumber,
    this.healthProgress, // <-- Hapus 'required'
    this.medicationStatus, // <-- Hapus 'required'
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      fullname: json['fullname'],
      email: json['email'],
      gender: json['gender'],
      birthDate: json['birth_date'],
      phoneNumber: json['phone_number'],
      
      // --- PERBAIKI LOGIKA PARSING DI SINI ---
      // Cek apakah 'health_progress' ada sebelum di-parse
      healthProgress: json.containsKey('health_progress') && json['health_progress'] != null
          ? HealthProgress.fromJson(json['health_progress'])
          : null,
      // Cek apakah 'medication_status' ada sebelum di-parse
      medicationStatus: json.containsKey('medication_status') && json['medication_status'] != null
          ? MedicationStatus.fromJson(json['medication_status'])
          : null,
    );
  }
}