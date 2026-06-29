import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Keys
  static const String _currentUserKey = 'current_user';
  static const String _usersKey = 'registered_users';
  static const String _appointmentsKey = 'appointments';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _hasSeenOnboardingKey = 'has_seen_onboarding';
  static const String _darkModeKey = 'dark_mode';
  static const String _notificationsEnabledKey = 'notifications_enabled';
  static const String _languageKey = 'language';

  // Auth
  static bool get isLoggedIn => _prefs.getBool(_isLoggedInKey) ?? false;
  static Future<void> setLoggedIn(bool val) =>
      _prefs.setBool(_isLoggedInKey, val);

  static bool get hasSeenOnboarding =>
      _prefs.getBool(_hasSeenOnboardingKey) ?? false;
  static Future<void> setHasSeenOnboarding(bool val) =>
      _prefs.setBool(_hasSeenOnboardingKey, val);

  // Current user
  static String? get currentUser => _prefs.getString(_currentUserKey);
  static Future<void> setCurrentUser(String userJson) =>
      _prefs.setString(_currentUserKey, userJson);
  static Future<void> removeCurrentUser() =>
      _prefs.remove(_currentUserKey);

  // Registered users list (stored as JSON array string)
  static String get registeredUsers =>
      _prefs.getString(_usersKey) ?? '[]';
  static Future<void> setRegisteredUsers(String usersJson) =>
      _prefs.setString(_usersKey, usersJson);

  // Appointments
  static String get appointments =>
      _prefs.getString(_appointmentsKey) ?? '[]';
  static Future<void> setAppointments(String json) =>
      _prefs.setString(_appointmentsKey, json);

  // Settings
  static bool get darkMode => _prefs.getBool(_darkModeKey) ?? false;
  static Future<void> setDarkMode(bool val) =>
      _prefs.setBool(_darkModeKey, val);

  static bool get notificationsEnabled =>
      _prefs.getBool(_notificationsEnabledKey) ?? true;
  static Future<void> setNotificationsEnabled(bool val) =>
      _prefs.setBool(_notificationsEnabledKey, val);

  static String get language => _prefs.getString(_languageKey) ?? 'ar';
  static Future<void> setLanguage(String val) =>
      _prefs.setString(_languageKey, val);

  // Logout
  static Future<void> logout() async {
    await _prefs.setBool(_isLoggedInKey, false);
    await _prefs.remove(_currentUserKey);
  }

  // Clear all
  static Future<void> clearAll() => _prefs.clear();
}
