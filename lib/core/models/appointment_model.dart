import 'dart:convert';

class AppointmentModel {
  final String id;
  final String doctorName;
  final String specialty;
  final String date;
  final String time;
  final String period; // صباحاً / مساءً
  final String location;
  final String status; // upcoming, completed, cancelled
  final String userId;
  final DateTime createdAt;

  AppointmentModel({
    required this.id,
    required this.doctorName,
    required this.specialty,
    required this.date,
    required this.time,
    required this.period,
    this.location = 'العيادة الرئيسية، الطابق 2',
    this.status = 'upcoming',
    required this.userId,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  String get doctorInitials {
    final parts = doctorName.replaceAll('د. ', '').trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]} ${parts[1][0]}';
    return parts.isNotEmpty ? parts[0][0] : '?';
  }

  String get statusLabel {
    switch (status) {
      case 'upcoming':
        return 'قادمة';
      case 'completed':
        return 'مكتمل';
      case 'cancelled':
        return 'ملغي';
      default:
        return status;
    }
  }

  AppointmentModel copyWith({
    String? doctorName,
    String? specialty,
    String? date,
    String? time,
    String? period,
    String? location,
    String? status,
  }) {
    return AppointmentModel(
      id: id,
      doctorName: doctorName ?? this.doctorName,
      specialty: specialty ?? this.specialty,
      date: date ?? this.date,
      time: time ?? this.time,
      period: period ?? this.period,
      location: location ?? this.location,
      status: status ?? this.status,
      userId: userId,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'doctorName': doctorName,
        'specialty': specialty,
        'date': date,
        'time': time,
        'period': period,
        'location': location,
        'status': status,
        'userId': userId,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppointmentModel.fromJson(Map<String, dynamic> json) =>
      AppointmentModel(
        id: json['id'] ?? '',
        doctorName: json['doctorName'] ?? '',
        specialty: json['specialty'] ?? '',
        date: json['date'] ?? '',
        time: json['time'] ?? '',
        period: json['period'] ?? '',
        location: json['location'] ?? '',
        status: json['status'] ?? 'upcoming',
        userId: json['userId'] ?? '',
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'])
            : DateTime.now(),
      );

  static String encodeList(List<AppointmentModel> list) =>
      jsonEncode(list.map((e) => e.toJson()).toList());

  static List<AppointmentModel> decodeList(String source) =>
      (jsonDecode(source) as List)
          .map((e) => AppointmentModel.fromJson(e))
          .toList();
}
