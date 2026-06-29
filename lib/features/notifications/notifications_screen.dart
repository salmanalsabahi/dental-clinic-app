import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = [
      _NotifData(icon: Icons.calendar_today_outlined, color: AppColors.primary, title: 'تذكير بالموعد', body: 'لديك موعد غداً الساعة 10:30 صباحاً مع د. سارة اليماني', time: 'منذ ساعة', isRead: false),
      _NotifData(icon: Icons.check_circle_outline, color: AppColors.success, title: 'تم تأكيد الموعد', body: 'تم تأكيد موعدك يوم الثلاثاء 1 يوليو بنجاح', time: 'منذ 3 ساعات', isRead: false),
      _NotifData(icon: Icons.local_offer_outlined, color: AppColors.warning, title: 'عرض خاص 🎉', body: 'خصم 30% على تبييض الأسنان حتى نهاية الشهر', time: 'أمس', isRead: true),
      _NotifData(icon: Icons.medical_services_outlined, color: AppColors.primaryLight, title: 'نتائج الفحص', body: 'تقرير فحصك الأخير جاهز للمراجعة', time: 'منذ يومين', isRead: true),
      _NotifData(icon: Icons.star_outline, color: AppColors.gold, title: 'قيّم تجربتك', body: 'كيف كانت زيارتك الأخيرة؟ شاركنا رأيك', time: 'منذ 3 أيام', isRead: true),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20),
        ),
        title: Text('الإشعارات', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {},
            child: Text('قراءة الكل', style: GoogleFonts.cairo(fontSize: 12, color: Colors.white70)),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter row
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildChip('الكل', true),
                const SizedBox(width: 8),
                _buildChip('المواعيد', false),
                const SizedBox(width: 8),
                _buildChip('العروض', false),
              ],
            ),
          ),
          // Notifications list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final n = notifications[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: n.isRead ? AppColors.cardWhite : AppColors.actionTeal.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(16),
                    border: n.isRead ? null : Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2))],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Unread dot
                      if (!n.isRead)
                        Container(
                          width: 8, height: 8,
                          margin: const EdgeInsets.only(top: 6, left: 8),
                          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                        ),
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(color: n.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                        child: Icon(n.icon, color: n.color, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: Text(n.title, style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
                                Text(n.time, style: GoogleFonts.cairo(fontSize: 11, color: AppColors.textHint)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(n.body, style: AppTextStyles.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label, bool selected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        gradient: selected ? AppColors.primaryGradient : null,
        color: selected ? null : AppColors.cardWhite,
        borderRadius: BorderRadius.circular(20),
        border: selected ? null : Border.all(color: AppColors.surfaceGray),
      ),
      child: Text(label, style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w600, color: selected ? Colors.white : AppColors.textSecondary)),
    );
  }
}

class _NotifData {
  final IconData icon;
  final Color color;
  final String title, body, time;
  final bool isRead;
  _NotifData({required this.icon, required this.color, required this.title, required this.body, required this.time, required this.isRead});
}
