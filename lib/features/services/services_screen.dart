import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = [
      _ServiceItem(
        icon: Icons.cleaning_services_rounded,
        title: 'تنظيف وتلميع الأسنان',
        subtitle: 'إزالة الجير والبقع بأحدث الأجهزة',
        price: '15,000 ر.ي',
        color: AppColors.actionTeal,
        iconColor: AppColors.primary,
      ),
      _ServiceItem(
        icon: Icons.auto_fix_high,
        title: 'تبييض الأسنان (زوم)',
        subtitle: 'ابتسامة مشرقة في جلسة واحدة',
        price: '50,000 ر.ي',
        color: AppColors.actionAmber,
        iconColor: AppColors.warning,
      ),
      _ServiceItem(
        icon: Icons.healing_rounded,
        title: 'حشوات تجميلية',
        subtitle: 'حشوات بلون الأسنان الطبيعي',
        price: '10,000 ر.ي',
        color: AppColors.actionGreen,
        iconColor: AppColors.success,
      ),
      _ServiceItem(
        icon: Icons.straighten_rounded,
        title: 'تقويم الأسنان',
        subtitle: 'تقويم شفاف ومعدني بأحدث التقنيات',
        price: '200,000 ر.ي',
        color: AppColors.actionPurple,
        iconColor: const Color(0xFF7C3AED),
      ),
      _ServiceItem(
        icon: Icons.add_circle_outline,
        title: 'زراعة الأسنان',
        subtitle: 'زراعة ألمانية وكورية بضمان',
        price: '150,000 ر.ي',
        color: AppColors.actionTeal,
        iconColor: AppColors.primaryDark,
      ),
      _ServiceItem(
        icon: Icons.emergency_rounded,
        title: 'علاج العصب',
        subtitle: 'علاج جذور الأسنان بدون ألم',
        price: '25,000 ر.ي',
        color: const Color(0xFFFFEBEE),
        iconColor: AppColors.error,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20),
        ),
        title: Text(
          'الخدمات الطبية',
          style: GoogleFonts.cairo(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                textDirection: TextDirection.rtl,
                style: GoogleFonts.cairo(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'ابحث عن خدمة...',
                  hintStyle: GoogleFonts.cairo(
                    fontSize: 14,
                    color: AppColors.textHint,
                  ),
                  prefixIcon: Icon(Icons.search,
                      color: AppColors.textHint, size: 22),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                ),
              ),
            ),
          ),

          // Filter chips
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildFilterChip('الكل', true),
                _buildFilterChip('تجميلي', false),
                _buildFilterChip('علاجي', false),
                _buildFilterChip('وقائي', false),
                _buildFilterChip('جراحي', false),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Services list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: services.length,
              itemBuilder: (context, index) {
                final service = services[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.cardWhite,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: service.color,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(service.icon,
                            color: service.iconColor, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              service.title,
                              style: GoogleFonts.cairo(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              service.subtitle,
                              style: AppTextStyles.caption,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            service.price,
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.actionTeal,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'احجز',
                              style: GoogleFonts.cairo(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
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

  Widget _buildFilterChip(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      child: ChoiceChip(
        label: Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
        selected: isSelected,
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.cardWhite,
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.surfaceGray,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        onSelected: (_) {},
      ),
    );
  }
}

class _ServiceItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final String price;
  final Color color;
  final Color iconColor;

  _ServiceItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.color,
    required this.iconColor,
  });
}
