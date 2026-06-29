import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';

// Auth state
class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;

  AuthState({this.user, this.isLoading = false, this.error});

  bool get isLoggedIn => user != null;

  AuthState copyWith({UserModel? user, bool? isLoading, String? error, bool clearUser = false}) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState()) {
    _loadUser();
  }

  void _loadUser() {
    final userJson = StorageService.currentUser;
    if (userJson != null && StorageService.isLoggedIn) {
      state = AuthState(user: UserModel.decode(userJson));
    }
  }

  // Register
  Future<String?> register({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    String birthDate = '',
    String gender = 'ذكر',
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    // Load existing users
    final usersJson = StorageService.registeredUsers;
    final List<dynamic> users = jsonDecode(usersJson);

    // Check if phone already registered
    final existing = users.any((u) => u['phone'] == phone);
    if (existing) {
      state = state.copyWith(isLoading: false, error: 'رقم الجوال مسجل مسبقاً');
      return 'رقم الجوال مسجل مسبقاً';
    }

    // Check if email already registered
    if (email.isNotEmpty) {
      final emailExists = users.any((u) => u['email'] == email);
      if (emailExists) {
        state = state.copyWith(isLoading: false, error: 'البريد الإلكتروني مسجل مسبقاً');
        return 'البريد الإلكتروني مسجل مسبقاً';
      }
    }

    // Create user
    final user = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      fullName: fullName,
      phone: phone,
      email: email,
      password: password,
      birthDate: birthDate,
      gender: gender,
    );

    // Save to users list
    users.add(user.toJson());
    await StorageService.setRegisteredUsers(jsonEncode(users));

    // Set as current user
    await StorageService.setCurrentUser(user.encode());
    await StorageService.setLoggedIn(true);

    state = AuthState(user: user);
    return null; // success
  }

  // Login
  Future<String?> login({
    required String phone,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    final usersJson = StorageService.registeredUsers;
    final List<dynamic> users = jsonDecode(usersJson);

    // Find user by phone
    final userMap = users.cast<Map<String, dynamic>>().where(
      (u) => u['phone'] == phone && u['password'] == password,
    );

    if (userMap.isEmpty) {
      state = state.copyWith(isLoading: false, error: 'رقم الجوال أو كلمة المرور غير صحيحة');
      return 'رقم الجوال أو كلمة المرور غير صحيحة';
    }

    final user = UserModel.fromJson(userMap.first);
    await StorageService.setCurrentUser(user.encode());
    await StorageService.setLoggedIn(true);

    state = AuthState(user: user);
    return null; // success
  }

  // Social Login
  Future<String?> socialLogin(String provider) async {
    state = state.copyWith(isLoading: true, error: null);
    
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    final usersJson = StorageService.registeredUsers;
    final List<dynamic> users = jsonDecode(usersJson);

    // Mock unique phone/email for social accounts
    final phone = provider == 'Google' ? '000000001' : '000000002';
    
    var userMap = users.cast<Map<String, dynamic>>().where((u) => u['phone'] == phone);
    
    UserModel user;
    if (userMap.isEmpty) {
      // First time social login - create an account
      user = UserModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        fullName: 'مستخدم $provider',
        phone: phone,
        email: 'user@$provider.com',
        password: 'social_login',
        birthDate: '',
        gender: 'ذكر',
      );
      users.add(user.toJson());
      await StorageService.setRegisteredUsers(jsonEncode(users));
    } else {
      user = UserModel.fromJson(userMap.first);
    }

    await StorageService.setCurrentUser(user.encode());
    await StorageService.setLoggedIn(true);

    state = AuthState(user: user);
    return null; // success
  }

  // Update profile
  Future<void> updateProfile(UserModel updated) async {
    // Update in users list
    final usersJson = StorageService.registeredUsers;
    final List<dynamic> users = jsonDecode(usersJson);
    final index = users.indexWhere((u) => u['id'] == updated.id);
    if (index != -1) {
      users[index] = updated.toJson();
      await StorageService.setRegisteredUsers(jsonEncode(users));
    }
    await StorageService.setCurrentUser(updated.encode());
    state = AuthState(user: updated);
  }

  // Logout
  Future<void> logout() async {
    await StorageService.logout();
    state = AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
