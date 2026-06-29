import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20)),
        title: Text('من نحن', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Image / Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), shape: BoxShape.circle),
                    child: const Icon(Icons.medical_services_rounded, color: Colors.white, size: 40),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'مركز الدكتورة شذى اليزيدي',
                    style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'الوجهة الأولى في اليمن لطب وجراحة الفم وزراعة الأسنان، حيث نجمع بين الخبرة العميقة والتكنولوجيا المتقدمة لنمنحك ابتسامة صحية تدوم.',
                    style: GoogleFonts.cairo(fontSize: 14, color: Colors.white.withValues(alpha: 0.8), height: 1.5),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Clinic Section
                  _buildSectionTitle('عيادة الدكتورة شذى اليزيدي', Icons.apartment_rounded),
                  const SizedBox(height: 12),
                  Text(
                    'تقدم عيادة الدكتورة شذى اليزيدي أعلى مستويات الرعاية الصحية في مجال طب وجراحة الفم والأسنان، مع التركيز على الجودة والابتكار في التشخيص والعلاج. تتميز العيادة بخبرة طبية متميزة يقودها فريق متخصص تحت إشراف الدكتورة شذى، التي تحمل سنوات من الخبرة والمهارة.',
                    style: GoogleFonts.cairo(fontSize: 14, height: 1.6, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  _buildFeatureItem('أحدث الأجهزة والتقنيات الطبية'),
                  _buildFeatureItem('فريق طبي متخصص وذو خبرة عالية'),
                  _buildFeatureItem('بيئة معقمة وآمنة بالكامل'),
                  
                  const SizedBox(height: 32),

                  // Vision and Mission
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildInfoCard('رؤيتنا', Icons.visibility_outlined, 'أن نكون المركز الرائد والأكثر ثقة في تقديم خدمات طب وجراحة الفم والأسنان في اليمن، من خلال الالتزام بأعلى معايير الجودة العالمية واستخدام أحدث التقنيات الطبية لتوفير رعاية آمنة وفعالة لكل مريض.'),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildInfoCard('رسالتنا', Icons.rocket_launch_outlined, 'تقديم رعاية صحية متكاملة لمرضانا مبنية على الثقة والشفافية. نسعى جاهدين لتحسين صحة الفم والأسنان ونشر الوعي الصحي، مع توفير بيئة مريحة وآمنة تضمن تجربة علاجية خالية من التوتر والقلق.'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Doctor Profile
                  _buildSectionTitle('عن الدكتورة شذى اليزيدي', Icons.person_rounded),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: AppColors.gold,
                              child: Text('ش ي', style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('الدكتورة شذى اليزيدي', style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                                  Text('استشارية جراحة الفم وزراعة وتجميل الأسنان', style: GoogleFonts.cairo(fontSize: 12, color: AppColors.primary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'تعد الدكتورة شذى اليزيدي من الكفاءات الطبية المتميزة في مجال جراحة الفم والأسنان. تتميز بخبرتها الواسعة التي تمتد لسنوات في تقديم حلول جراحية وتجميلية معقدة. تسعى دائماً لمواكبة أحدث التطورات العلمية لضمان حصول مرضاها على أفضل رعاية ممكنة.',
                          style: GoogleFonts.cairo(fontSize: 13, height: 1.6, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 16),
                        _buildHighlightBox('شهادات واعتمادات دولية', 'حاصلة على أرقى الشهادات في مجال زراعة وتجميل الأسنان من جامعات عالمية.', Icons.workspace_premium),
                        const SizedBox(height: 10),
                        _buildHighlightBox('خبرة جراحية متقدمة', 'أجرت مئات العمليات الجراحية المعقدة بنسب نجاح تتجاوز المقاييس العالمية.', Icons.health_and_safety_outlined),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // FAQ
                  _buildSectionTitle('الأسئلة الشائعة', Icons.help_outline_rounded),
                  const SizedBox(height: 4),
                  Text('إجابات لاستفساراتكم\nجمعنا لكم أهم الأسئلة التي يطرحها مرضانا لتوفير كافة المعلومات التي تحتاجونها قبل زيارتنا.',
                    style: GoogleFonts.cairo(fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 16),
                  
                  _buildFaqItem('هل الاستشارة الأولية والكشف مجاني؟', 'يختلف ذلك بناءً على العروض الحالية وحالة المريض. يرجى التواصل مع الاستقبال للحصول على التفاصيل المحدثة.'),
                  _buildFaqItem('هل توفرون خيارات لتقسيط تكاليف العلاج؟', 'نعم، نوفر خيارات دفع مرنة وتسهيلات تناسب مختلف الحالات لضمان حصولك على الابتسامة التي تستحقها.'),
                  _buildFaqItem('هل عملية زراعة الأسنان مؤلمة؟', 'لا، عملية زراعة الأسنان تتم تحت تأثير التخدير الموضعي، مما يعني أنك لن تشعر بأي ألم أثناء الإجراء. كما يقوم فريقنا الطبي بوصف الأدوية المناسبة لضمان فترة تعافي مريحة وبدون مضاعفات.', isExpanded: true),
                  _buildFaqItem('كم تستغرق جلسة تبييض الأسنان بالليزر؟', 'تستغرق الجلسة عادة ما بين 45 إلى 60 دقيقة وتظهر النتائج فوراً بعد الجلسة.'),
                  _buildFaqItem('هل تقبلون بطاقات التأمين الطبي؟', 'نحن نتعاون مع العديد من شركات التأمين. يرجى إحضار بطاقة التأمين الخاصة بك عند الزيارة للتحقق من التغطية.'),
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(width: 8),
        Text(title, style: AppTextStyles.heading2),
      ],
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: AppColors.success, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(height: 12),
          Text(title, style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text(text, style: GoogleFonts.cairo(fontSize: 12, height: 1.6, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildHighlightBox(String title, String desc, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceGray,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.gold, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Text(desc, style: GoogleFonts.cairo(fontSize: 12, height: 1.5, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer, {bool isExpanded = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: ExpansionTile(
        initiallyExpanded: isExpanded,
        iconColor: AppColors.primary,
        collapsedIconColor: AppColors.textHint,
        title: Text(question, style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(answer, style: GoogleFonts.cairo(fontSize: 13, height: 1.6, color: AppColors.textSecondary)),
          ),
        ],
      ),
    );
  }
}
