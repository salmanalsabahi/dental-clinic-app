import 'dart:convert';

class UserModel {
  final String id;
  final String fullName;
  final String phone;
  final String email;
  final String password;
  final String birthDate;
  final String gender;

  UserModel({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.password,
    this.birthDate = '',
    this.gender = 'ذكر',
  });

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]} ${parts[1][0]}';
    }
    return fullName.isNotEmpty ? fullName[0] : '?';
  }

  String get firstName => fullName.split(' ').first;

  UserModel copyWith({
    String? fullName,
    String? phone,
    String? email,
    String? password,
    String? birthDate,
    String? gender,
  }) {
    return UserModel(
      id: id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      password: password ?? this.password,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'phone': phone,
        'email': email,
        'password': password,
        'birthDate': birthDate,
        'gender': gender,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] ?? '',
        fullName: json['fullName'] ?? '',
        phone: json['phone'] ?? '',
        email: json['email'] ?? '',
        password: json['password'] ?? '',
        birthDate: json['birthDate'] ?? '',
        gender: json['gender'] ?? 'ذكر',
      );

  String encode() => jsonEncode(toJson());
  static UserModel decode(String source) =>
      UserModel.fromJson(jsonDecode(source));
}
