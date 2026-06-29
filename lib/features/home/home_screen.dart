import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/appointments_provider.dart';
import '../../shared/widgets/bottom_nav_bar.dart';

import 'widgets/appointment_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentNavIndex = 0;

  void _onNavTap(int index) {
    setState(() => _currentNavIndex = index);
    switch (index) {
      case 1: context.push('/my-appointments'); break;
      case 2: context.push('/book-appointment'); break;
      case 3: context.push('/notifications'); break;
      case 4: context.push('/profile'); break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => context.go('/login'));
      return const SizedBox();
    }

    final appointments = ref.watch(userAppointmentsProvider(user.id));
    final upcoming = appointments.where((a) => a.status == 'upcoming').toList();
    final nextApt = upcoming.isNotEmpty ? upcoming.first : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        automaticallyImplyLeading: false,
        toolbarHeight: 70,
        elevation: 0,
        title: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('مرحباً، ${user.firstName} 👋', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            Text('كيف يمكننا مساعدتك اليوم؟', style: GoogleFonts.cairo(fontSize: 12, color: Colors.white.withValues(alpha: 0.8))),
          ])),
        ]),
        actions: [
          Stack(children: [
            IconButton(onPressed: () => context.push('/notifications'),
                icon: const Icon(Icons.notifications_outlined, color: Colors.white, size: 26)),
            if (upcoming.isNotEmpty)
              Positioned(top: 8, right: 8,
                  child: Container(width: 18, height: 18, decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
                      child: Center(child: Text('${upcoming.length}', style: GoogleFonts.cairo(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white))))),
          ]),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () => context.push('/profile'),
            child: CircleAvatar(radius: 18, backgroundColor: AppColors.gold,
                child: Text(user.initials, style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white))),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Banner
            _buildHeroBanner(context),
            
            // Next Appointment Reminder (if any)
            if (nextApt != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: AppointmentCard(
                  appointment: nextApt,
                  onCancel: () {
                    ref.read(userAppointmentsProvider(user.id).notifier).cancelAppointment(nextApt.id);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('تم إلغاء الموعد', style: GoogleFonts.cairo(color: Colors.white), textDirection: TextDirection.rtl),
                      backgroundColor: AppColors.warning, behavior: SnackBarBehavior.floating,
                    ));
                  },
                ),
              ),

            // Statistics
            const SizedBox(height: 24),
            _buildStatistics(),

            // Services Section
            const SizedBox(height: 32),
            _buildSectionHeader('خدماتنا الطبية', 'تخصصات متقدمة', () => context.push('/services')),
            const SizedBox(height: 16),
            _buildServicesList(),

            // Health Tips
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('نصائح لصحة فمك وأسنانك', style: AppTextStyles.heading2),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('خطوات بسيطة يومية تضمن لك ابتسامة صحية ومشرقة تدوم طويلاً', style: GoogleFonts.cairo(fontSize: 13, color: AppColors.textSecondary)),
            ),
            const SizedBox(height: 16),
            _buildTipsGrid(),

            // Testimonials
            const SizedBox(height: 32),
            _buildSectionHeader('آراء مرضانا', 'تجارب حقيقية', null),
            const SizedBox(height: 16),
            _buildTestimonialsList(),
            
            // Bottom CTA
            const SizedBox(height: 40),
            _buildBottomCTA(context),
            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(currentIndex: _currentNavIndex, onTap: _onNavTap),
    );
  }

  Widget _buildHeroBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
        image: DecorationImage(
          image: const NetworkImage('https://www.transparenttextures.com/patterns/cubes.png'), // Subtle texture
          colorFilter: ColorFilter.mode(Colors.black.withValues(alpha: 0.05), BlendMode.dstATop),
          fit: BoxFit.cover,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
            child: Text('استشارية جراحة الفم وزراعة الأسنان', style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.gold)),
          ),
          const SizedBox(height: 16),
          Text('مركز الدكتورة\nشذى اليزيدي', style: GoogleFonts.cairo(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white, height: 1.2)),
          const SizedBox(height: 12),
          Text(
            'نقدم رعاية صحية متخصصة ومتقدمة في طب وجراحة الفم وتجميل الأسنان، باستخدام أحدث التقنيات العالمية لضمان أفضل النتائج لمرضانا في صنعاء.',
            style: GoogleFonts.cairo(fontSize: 13, height: 1.6, color: Colors.white.withValues(alpha: 0.8)),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => context.push('/book-appointment'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: AppColors.primaryDark,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: Text('احجز استشارة', style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.push('/about'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text('عن المركز', style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _statItem('4.8', 'تقييم المرضى', Icons.star_rounded, AppColors.gold),
          _statItem('20+', 'عاماً من الخبرة', Icons.workspace_premium_rounded, AppColors.primary),
          _statItem('5k+', 'عملية ناجحة', Icons.check_circle_rounded, AppColors.success),
          _statItem('1', 'مركز متخصص', Icons.business_rounded, AppColors.actionTeal),
        ],
      ),
    );
  }

  Widget _statItem(String value, String label, IconData icon, Color color) {
    return Container(
      width: 110,
      margin: const EdgeInsets.only(left: 12),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(value, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text(label, style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle, VoidCallback? onSeeAll) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(subtitle, style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
              Text(title, style: AppTextStyles.heading2),
            ],
          ),
          if (onSeeAll != null)
            TextButton(
              onPressed: onSeeAll,
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(50, 30), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              child: Text('الكل', style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary)),
            ),
        ],
      ),
    );
  }

  Widget _buildServicesList() {
    final services = [
      {'title': 'جراحة الفم والخلع', 'desc': 'إجراءات جراحية دقيقة لخلع الأسنان وعلاج مشاكل الفم المعقدة.', 'icon': Icons.medical_services_outlined},
      {'title': 'أفضل أنواع الزراعة', 'desc': 'استعادة الأسنان المفقودة بأفضل أنواع الزرعات العالمية لتدوم طويلاً.', 'icon': Icons.airline_seat_flat_angled_outlined},
      {'title': 'فينير الأسنان الضوئي', 'desc': 'تحسين مظهر الابتسامة بجلسة واحدة باستخدام أحدث التقنيات.', 'icon': Icons.auto_awesome_outlined},
      {'title': 'تركيبات زيركون وE-max', 'desc': 'تيجان وجسور متينة وذات مظهر طبيعي لحماية الأسنان التالفة.', 'icon': Icons.shield_outlined},
      {'title': 'علاج وجراحة اللثة', 'desc': 'رعاية شاملة لصحة اللثة وعلاج الالتهابات والتورمات.', 'icon': Icons.health_and_safety_outlined},
      {'title': 'تصميم ابتسامة هوليوود', 'desc': 'ابتسامة مثالية ومشرقة تناسب ملامح وجهك.', 'icon': Icons.sentiment_very_satisfied_outlined},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: services.map((s) => _serviceCard(s['title'] as String, s['desc'] as String, s['icon'] as IconData)).toList(),
      ),
    );
  }

  Widget _serviceCard(String title, String desc, IconData icon) {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(left: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.surfaceGray),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.primary, size: 28),
          ),
          const SizedBox(height: 16),
          Text(title, style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text(desc, style: GoogleFonts.cairo(fontSize: 12, height: 1.5, color: AppColors.textSecondary), maxLines: 3, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 16),
          InkWell(
            onTap: () => context.push('/services'),
            child: Row(
              children: [
                Text('تفاصيل الخدمة', style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.primary),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipsGrid() {
    final tips = [
      {'title': 'تفريش الأسنان مرتين', 'desc': 'احرص على تفريش أسنانك مرتين يومياً على الأقل لمدة دقيقتين بمعجون يحتوي على الفلورايد.', 'icon': Icons.clean_hands_rounded, 'color': AppColors.actionTeal},
      {'title': 'استخدام خيط الأسنان', 'desc': 'استخدم خيط الأسنان الطبي مرة واحدة يومياً لإزالة البقايا التي لا تصل إليها الفرشاة.', 'icon': Icons.line_style_rounded, 'color': AppColors.actionAmber},
      {'title': 'زيارة دورية للطبيب', 'desc': 'قم بزيارة طبيب الأسنان كل 6 أشهر لإجراء الفحص الدوري وتنظيف الجير.', 'icon': Icons.calendar_today_rounded, 'color': AppColors.primary},
      {'title': 'غذاء صحي ومتوازن', 'desc': 'قلل من تناول السكريات والمشروبات الغازية، وأكثر من شرب الماء والفواكه.', 'icon': Icons.apple_rounded, 'color': AppColors.success},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _tipCard(tips[0])),
              const SizedBox(width: 12),
              Expanded(child: _tipCard(tips[1])),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _tipCard(tips[2])),
              const SizedBox(width: 12),
              Expanded(child: _tipCard(tips[3])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tipCard(Map<String, dynamic> tip) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (tip['color'] as Color).withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: (tip['color'] as Color).withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(tip['icon'] as IconData, color: tip['color'] as Color, size: 28),
          const SizedBox(height: 12),
          Text(tip['title'] as String, style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 6),
          Text(tip['desc'] as String, style: GoogleFonts.cairo(fontSize: 11, height: 1.5, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildTestimonialsList() {
    final reviews = [
      {'name': 'أحمد الوصابي', 'text': 'الدكتورة شذى من أكفأ الجراحين في اليمن. أجريت عندها عملية زراعة وكانت النتائج ممتازة جداً.', 'rate': 5},
      {'name': 'خالد الصنعاني', 'text': 'مركز مجهز بأحدث الأجهزة وتعامل راقي جداً. شكراً للدكتورة شذى وفريقها على الاهتمام الرائع.', 'rate': 5},
      {'name': 'يحيى الحيمي', 'text': 'دقة في المواعيد واحترافية عالية في العمل الجراحي والتجميلي. أنصح بزيارة العيادة بشدة.', 'rate': 5},
      {'name': 'سارة محمد', 'text': 'تجربتي مع تقويم الأسنان كانت رائعة، الدكتورة شذى متميزة جداً وتشرح كل خطوة بالتفصيل.', 'rate': 5},
    ];

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: reviews.map((r) => _reviewCard(r['name'] as String, r['text'] as String)).toList(),
          ),
        ),
        const SizedBox(height: 16),
        TextButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.rate_review_outlined, size: 18, color: AppColors.primary),
          label: Text('أضف تقييمك', style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary)),
          style: TextButton.styleFrom(backgroundColor: AppColors.primary.withValues(alpha: 0.1), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        ),
      ],
    );
  }

  Widget _reviewCard(String name, String text) {
    return Container(
      width: 260,
      margin: const EdgeInsets.only(left: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(5, (index) => const Icon(Icons.star_rounded, color: AppColors.gold, size: 16)),
          ),
          const SizedBox(height: 12),
          Text('"$text"', style: GoogleFonts.cairo(fontSize: 13, height: 1.6, color: AppColors.textPrimary, fontStyle: FontStyle.italic)),
          const SizedBox(height: 16),
          Row(
            children: [
              CircleAvatar(radius: 16, backgroundColor: AppColors.surfaceGray, child: Text(name[0], style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary))),
              const SizedBox(width: 10),
              Text(name, style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomCTA(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        children: [
          const Icon(Icons.calendar_today_rounded, color: AppColors.gold, size: 40),
          const SizedBox(height: 16),
          Text('هل تحتاج إلى استشارة جراحية؟', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          Text('احجز موعدك الآن مع الدكتورة شذى اليزيدي للحصول على تشخيص دقيق وخطة علاج متكاملة.',
            style: GoogleFonts.cairo(fontSize: 13, height: 1.6, color: Colors.white.withValues(alpha: 0.8)), textAlign: TextAlign.center),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => context.push('/book-appointment'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text('احجز موعدك الآن', style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
