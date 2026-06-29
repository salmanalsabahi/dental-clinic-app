import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/appointment_model.dart';
import '../services/storage_service.dart';

class AppointmentsNotifier extends StateNotifier<List<AppointmentModel>> {
  final String userId;

  AppointmentsNotifier(this.userId) : super([]) {
    _load();
  }

  void _load() {
    final json = StorageService.appointments;
    final all = AppointmentModel.decodeList(json);
    state = all.where((a) => a.userId == userId).toList();
  }

  Future<void> _saveAll() async {
    // Load all appointments, replace current user's, save back
    final json = StorageService.appointments;
    final all = AppointmentModel.decodeList(json);
    final others = all.where((a) => a.userId != userId).toList();
    final combined = [...others, ...state];
    await StorageService.setAppointments(AppointmentModel.encodeList(combined));
  }

  // Create
  Future<void> addAppointment(AppointmentModel apt) async {
    state = [...state, apt];
    await _saveAll();
  }

  // Update
  Future<void> updateAppointment(AppointmentModel apt) async {
    state = state.map((a) => a.id == apt.id ? apt : a).toList();
    await _saveAll();
  }

  // Delete
  Future<void> deleteAppointment(String id) async {
    state = state.where((a) => a.id != id).toList();
    await _saveAll();
  }

  // Cancel
  Future<void> cancelAppointment(String id) async {
    state = state.map((a) => a.id == id ? a.copyWith(status: 'cancelled') : a).toList();
    await _saveAll();
  }

  // Complete
  Future<void> completeAppointment(String id) async {
    state = state.map((a) => a.id == id ? a.copyWith(status: 'completed') : a).toList();
    await _saveAll();
  }

  // Get by status
  List<AppointmentModel> getByStatus(String status) =>
      state.where((a) => a.status == status).toList();

  // Get next upcoming
  AppointmentModel? get nextUpcoming {
    final upcoming = getByStatus('upcoming');
    return upcoming.isNotEmpty ? upcoming.first : null;
  }
}

final appointmentsProvider =
    StateNotifierProvider<AppointmentsNotifier, List<AppointmentModel>>((ref) {
  return AppointmentsNotifier('');
});

// Family provider that takes userId
final userAppointmentsProvider = StateNotifierProvider.family<
    AppointmentsNotifier, List<AppointmentModel>, String>((ref, userId) {
  return AppointmentsNotifier(userId);
});
