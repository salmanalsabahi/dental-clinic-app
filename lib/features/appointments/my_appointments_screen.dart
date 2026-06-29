import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/models/appointment_model.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/appointments_provider.dart';

class MyAppointmentsScreen extends ConsumerStatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  ConsumerState<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends ConsumerState<MyAppointmentsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    if (user == null) return const SizedBox();

    final allApts = ref.watch(userAppointmentsProvider(user.id));
    final upcoming = allApts.where((a) => a.status == 'upcoming').toList();
    final completed = allApts.where((a) => a.status == 'completed').toList();
    final cancelled = allApts.where((a) => a.status == 'cancelled').toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20)),
        title: Text('مواعيدي', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController, indicatorColor: Colors.white, indicatorWeight: 3,
          labelStyle: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600),
          unselectedLabelStyle: GoogleFonts.cairo(fontSize: 13),
          labelColor: Colors.white, unselectedLabelColor: Colors.white60,
          tabs: [
            Tab(text: 'القادمة (${upcoming.length})'),
            Tab(text: 'مكتملة (${completed.length})'),
            Tab(text: 'ملغية (${cancelled.length})'),
          ],
        ),
      ),
      body: TabBarView(controller: _tabController, children: [
        _buildList(upcoming, user.id, showActions: true),
        _buildList(completed, user.id),
        _buildList(cancelled, user.id),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/book-appointment'),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('حجز جديد', style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
      ),
    );
  }

  Widget _buildList(List<AppointmentModel> apts, String userId, {bool showActions = false}) {
    if (apts.isEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.calendar_today_outlined, size: 60, color: AppColors.textHint.withValues(alpha: 0.3)),
        const SizedBox(height: 16),
        Text('لا توجد مواعيد', style: GoogleFonts.cairo(fontSize: 16, color: AppColors.textHint)),
      ]));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16), itemCount: apts.length,
      itemBuilder: (context, i) {
        final apt = apts[i];
        return Dismissible(
          key: Key(apt.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerLeft, padding: const EdgeInsets.only(left: 20),
            decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(18)),
            child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
          ),
          confirmDismiss: (_) => _confirmDelete(apt),
          onDismissed: (_) => ref.read(userAppointmentsProvider(userId).notifier).deleteAppointment(apt.id),
          child: Container(
            margin: const EdgeInsets.only(bottom: 14), padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.cardWhite, borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))]),
            child: Column(children: [
              Row(children: [
                CircleAvatar(radius: 24, backgroundColor: _statusColor(apt.status).withValues(alpha: 0.15),
                    child: Text(apt.doctorInitials, style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.bold, color: _statusColor(apt.status)))),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(apt.doctorName, style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  const SizedBox(height: 2),
                  Text(apt.specialty, style: AppTextStyles.caption),
                ])),
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: _statusColor(apt.status).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                    child: Text(apt.statusLabel, style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w600, color: _statusColor(apt.status)))),
              ]),
              const SizedBox(height: 12),
              Divider(height: 1, color: AppColors.surfaceGray),
              const SizedBox(height: 12),
              Row(children: [
                Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.textHint), const SizedBox(width: 6),
                Text(apt.date, style: AppTextStyles.caption), const SizedBox(width: 16),
                Icon(Icons.access_time, size: 14, color: AppColors.textHint), const SizedBox(width: 6),
                Text('${apt.time} ${apt.period}', style: AppTextStyles.caption),
              ]),
              if (showActions) ...[
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: OutlinedButton(
                    onPressed: () => _editAppointment(apt, userId),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.primary), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    child: Text('تعديل', style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
                  )),
                  const SizedBox(width: 8),
                  Expanded(child: OutlinedButton(
                    onPressed: () => ref.read(userAppointmentsProvider(userId).notifier).completeAppointment(apt.id),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.success), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    child: Text('مكتمل', style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.success)),
                  )),
                  const SizedBox(width: 8),
                  Expanded(child: TextButton(
                    onPressed: () => ref.read(userAppointmentsProvider(userId).notifier).cancelAppointment(apt.id),
                    child: Text('إلغاء', style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.error)),
                  )),
                ]),
              ],
            ]),
          ),
        );
      },
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'upcoming': return AppColors.primary;
      case 'completed': return AppColors.success;
      case 'cancelled': return AppColors.error;
      default: return AppColors.textHint;
    }
  }

  Future<bool?> _confirmDelete(AppointmentModel apt) {
    return showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('حذف الموعد', style: GoogleFonts.cairo(fontWeight: FontWeight.bold), textDirection: TextDirection.rtl),
      content: Text('هل أنت متأكد من حذف موعد ${apt.doctorName}؟', style: GoogleFonts.cairo(), textDirection: TextDirection.rtl),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('لا', style: GoogleFonts.cairo(color: AppColors.textSecondary))),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('نعم، احذف', style: GoogleFonts.cairo(color: AppColors.error))),
      ],
    ));
  }

  void _editAppointment(AppointmentModel apt, String userId) {
    final timeCtrl = TextEditingController(text: apt.time);
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
        decoration: BoxDecoration(color: AppColors.cardWhite, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.surfaceGray, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Text('تعديل الموعد', style: AppTextStyles.heading2),
          const SizedBox(height: 16),
          TextField(controller: timeCtrl, textDirection: TextDirection.rtl,
              style: GoogleFonts.cairo(fontSize: 14),
              decoration: InputDecoration(labelText: 'الوقت الجديد', labelStyle: GoogleFonts.cairo(), prefixIcon: const Icon(Icons.access_time),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)))),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: OutlinedButton(
              onPressed: () => Navigator.pop(ctx),
              style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14)),
              child: Text('إلغاء', style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            )),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton(
              onPressed: () {
                final updated = apt.copyWith(time: timeCtrl.text.trim());
                ref.read(userAppointmentsProvider(userId).notifier).updateAppointment(updated);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('تم تعديل الموعد بنجاح ✅', style: GoogleFonts.cairo(color: Colors.white), textDirection: TextDirection.rtl),
                  backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ));
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14)),
              child: Text('حفظ التعديل', style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
            )),
          ]),
        ]),
      ),
    );
  }
}
