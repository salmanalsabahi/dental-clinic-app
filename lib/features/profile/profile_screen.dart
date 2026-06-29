import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/appointments_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/services/storage_service.dart';
import '../../shared/widgets/custom_button.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _notificationsEnabled = StorageService.notificationsEnabled;
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final user = ref.watch(authProvider).user;
    if (user == null) return const SizedBox();

    final apts = ref.watch(userAppointmentsProvider(user.id));
    final total = apts.length;
    final completed = apts.where((a) => a.status == 'completed').length;
    final score = total > 0 ? ((completed / total) * 100).toInt() : 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(child: Column(children: [
        // Header
        Container(
          width: double.infinity, padding: const EdgeInsets.only(bottom: 30),
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32))),
          child: SafeArea(child: Column(children: [
            Padding(padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20)),
                  Text('حسابي', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                  const SizedBox(width: 48),
                ])),
            const SizedBox(height: 16),
            CircleAvatar(radius: 44, backgroundColor: AppColors.gold,
                child: Text(user.initials, style: GoogleFonts.cairo(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white))),
            const SizedBox(height: 12),
            Text(user.fullName, style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            Text('+967 ${user.phone}', style: GoogleFonts.cairo(fontSize: 13, color: Colors.white70)),
            if (user.email.isNotEmpty) Text(user.email, style: GoogleFonts.cairo(fontSize: 12, color: Colors.white60)),
          ])),
        ),
        const SizedBox(height: 16),

        // Stats
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Row(children: [
          _statCard('المواعيد', '$total', Icons.calendar_month_rounded, AppColors.primary),
          const SizedBox(width: 10),
          _statCard('المكتملة', '$completed', Icons.check_circle_outline, AppColors.success),
          const SizedBox(width: 10),
          _statCard('النسبة', '$score%', Icons.trending_up, AppColors.gold),
        ])),
        const SizedBox(height: 20),

        // Menu
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Container(
            decoration: BoxDecoration(color: AppColors.cardWhite, borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10)]),
            child: Column(children: [
              _menuItem(Icons.person_outline, 'المعلومات الشخصية', () => context.push('/edit-profile')),
              _div(),
              _menuItem(Icons.calendar_month, 'مواعيدي', () => context.push('/my-appointments')),
              _div(),
              _menuItem(Icons.medical_services_outlined, 'الخدمات الطبية', () => context.push('/services')),
              _div(),
              _menuItem(Icons.notifications_outlined, 'الإشعارات',
                  () => context.push('/notifications'),
                  trailing: Switch(value: _notificationsEnabled, onChanged: (v) {
                    setState(() => _notificationsEnabled = v);
                    StorageService.setNotificationsEnabled(v);
                  }, activeTrackColor: AppColors.primary)),
              _div(),
              _menuItem(Icons.dark_mode_outlined, 'الوضع الليلي', () {},
                  trailing: Switch(value: settings.isDarkMode, onChanged: (v) {
                    ref.read(settingsProvider.notifier).toggleDarkMode(v);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(v ? 'تم تفعيل الوضع الليلي' : 'تم إلغاء الوضع الليلي',
                          style: GoogleFonts.cairo(color: Colors.white), textDirection: TextDirection.rtl),
                      backgroundColor: AppColors.primary, behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ));
                  }, activeTrackColor: AppColors.primary)),
              _div(),
              _menuItem(Icons.language, 'اللغة', () => _showLanguageDialog(settings.language)),
              _div(),
              _menuItem(Icons.help_outline, 'المساعدة والدعم', () => _showHelpDialog()),
              _div(),
              _menuItem(Icons.headset_mic_rounded, 'اتصل بنا', () => context.push('/contact')),
              _div(),
              _menuItem(Icons.apartment_rounded, 'عن العيادة (من نحن)', () => context.push('/about')),
              _div(),
              _menuItem(Icons.info_outline, 'عن التطبيق', () => _showAboutDialog()),
              _div(),
              _menuItem(Icons.delete_forever_outlined, 'حذف الحساب', () => _showDeleteAccountDialog(), iconColor: AppColors.error),
            ]))),
        const SizedBox(height: 20),

        // Logout
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: CustomButton(
            text: 'تسجيل الخروج', type: CustomButtonType.outlined, icon: Icons.logout,
            onPressed: () => _showLogoutDialog())),
        const SizedBox(height: 32),
      ])),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Expanded(child: Container(padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.cardWhite, borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8)]),
        child: Column(children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 20)),
          const SizedBox(height: 8),
          Text(value, style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          Text(label, style: GoogleFonts.cairo(fontSize: 11, color: AppColors.textSecondary)),
        ])));
  }

  Widget _menuItem(IconData icon, String title, VoidCallback onTap, {Widget? trailing, Color? iconColor}) {
    return ListTile(onTap: onTap,
        leading: Icon(icon, color: iconColor ?? AppColors.primary, size: 22),
        title: Text(title, style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
        trailing: trailing ?? Icon(Icons.arrow_back_ios, size: 16, color: AppColors.textHint),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2));
  }

  Widget _div() => Divider(height: 1, indent: 56, color: AppColors.surfaceGray);

  void _showLogoutDialog() {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('تسجيل الخروج', style: GoogleFonts.cairo(fontWeight: FontWeight.bold), textDirection: TextDirection.rtl),
      content: Text('هل أنت متأكد من تسجيل الخروج؟', style: GoogleFonts.cairo(), textDirection: TextDirection.rtl),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('إلغاء', style: GoogleFonts.cairo(color: AppColors.textSecondary))),
        TextButton(onPressed: () {
          Navigator.pop(ctx);
          ref.read(authProvider.notifier).logout();
          context.go('/login');
        }, child: Text('خروج', style: GoogleFonts.cairo(color: AppColors.error, fontWeight: FontWeight.w600))),
      ],
    ));
  }

  void _showDeleteAccountDialog() {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('⚠️ حذف الحساب', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: AppColors.error), textDirection: TextDirection.rtl),
      content: Text('سيتم حذف جميع بياناتك نهائياً. هل أنت متأكد؟', style: GoogleFonts.cairo(), textDirection: TextDirection.rtl),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('إلغاء', style: GoogleFonts.cairo(color: AppColors.textSecondary))),
        TextButton(onPressed: () async {
          Navigator.pop(ctx);
          await StorageService.clearAll();
          if (mounted) context.go('/login');
        }, child: Text('حذف نهائي', style: GoogleFonts.cairo(color: AppColors.error, fontWeight: FontWeight.w600))),
      ],
    ));
  }

  void _showLanguageDialog(String currentLang) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('اختر اللغة', style: GoogleFonts.cairo(fontWeight: FontWeight.bold), textDirection: TextDirection.rtl),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(title: Text('العربية', style: GoogleFonts.cairo()), trailing: currentLang == 'ar' ? const Icon(Icons.check, color: AppColors.primary) : null,
            onTap: () { ref.read(settingsProvider.notifier).setLanguage('ar'); Navigator.pop(ctx); }),
        ListTile(title: Text('English', style: GoogleFonts.cairo()), trailing: currentLang == 'en' ? const Icon(Icons.check, color: AppColors.primary) : null,
            onTap: () { ref.read(settingsProvider.notifier).setLanguage('en'); Navigator.pop(ctx); }),
      ]),
    ));
  }

  void _showHelpDialog() {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('المساعدة والدعم', style: GoogleFonts.cairo(fontWeight: FontWeight.bold), textDirection: TextDirection.rtl),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('📞 رقم الدعم: 967-1-234567+', style: GoogleFonts.cairo(fontSize: 14), textDirection: TextDirection.rtl),
        const SizedBox(height: 8),
        Text('📧 البريد: support@pearldental.com', style: GoogleFonts.cairo(fontSize: 14), textDirection: TextDirection.rtl),
        const SizedBox(height: 8),
        Text('🕐 ساعات العمل: 8ص - 10م', style: GoogleFonts.cairo(fontSize: 14), textDirection: TextDirection.rtl),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text('إغلاق', style: GoogleFonts.cairo(color: AppColors.primary)))],
    ));
  }

  void _showAboutDialog() {
    showDialog(context: context, builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // App Logo
          Container(
            width: 80, height: 80,
            decoration: const BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle),
            child: const Icon(Icons.medical_services_rounded, color: Colors.white, size: 40),
          ),
          const SizedBox(height: 16),
          Text('Pearl Dental Care', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary)),
          Text('بيرل لطب الأسنان', style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.primaryDark)),
          const SizedBox(height: 6),
          Container(width: 40, height: 2, decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),

          // Description
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.surfaceGray, borderRadius: BorderRadius.circular(14)),
            child: Text(
              'تطبيق بيرل لطب الأسنان هو تطبيق متكامل لإدارة مواعيد عيادات الأسنان. يوفر تجربة سلسة للمرضى من خلال حجز المواعيد، متابعة صحة الأسنان، إدارة السجلات الطبية، والتواصل مع الأطباء. صُمم بأحدث تقنيات Flutter لتقديم أفضل تجربة مستخدم.',
              style: GoogleFonts.cairo(fontSize: 13, height: 1.6, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
            ),
          ),
          const SizedBox(height: 16),

          // Version
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: AppColors.actionTeal, borderRadius: BorderRadius.circular(8)),
              child: Text('الإصدار 1.0.0', style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
            ),
          ]),
          const SizedBox(height: 20),

          // Divider
          Divider(color: AppColors.surfaceGray),
          const SizedBox(height: 12),

          // Developer Section
          Text('المطور', style: GoogleFonts.cairo(fontSize: 12, color: AppColors.textHint)),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            CircleAvatar(radius: 20, backgroundColor: AppColors.gold,
                child: Text('س ص', style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white))),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('سلمان الصباحي', style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              Text('مطور تطبيقات Flutter', style: GoogleFonts.cairo(fontSize: 12, color: AppColors.textSecondary)),
            ]),
          ]),
          const SizedBox(height: 12),

          // Contact info
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.actionTeal.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.phone_outlined, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text('+967 749 747 12', style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary)),
            ]),
          ),
          const SizedBox(height: 16),

          // Copyright
          Text('© 2025 جميع الحقوق محفوظة', style: GoogleFonts.cairo(fontSize: 11, color: AppColors.textHint)),
          const SizedBox(height: 12),

          // Close button
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.pop(ctx),
              style: TextButton.styleFrom(
                backgroundColor: AppColors.surfaceGray,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text('إغلاق', style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary)),
            ),
          ),
        ]),
      ),
    ));
  }
}
