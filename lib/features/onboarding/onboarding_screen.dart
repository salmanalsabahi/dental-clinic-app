import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/services/storage_service.dart';
import '../../shared/widgets/custom_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingData> _pages = [
    _OnboardingData(icon: Icons.calendar_month_rounded, backgroundColor: AppColors.actionTeal, iconColor: AppColors.primary,
        title: 'احجز موعدك بكل سهولة', subtitle: 'عيادة أسنان متكاملة في راحة يدك'),
    _OnboardingData(icon: Icons.health_and_safety_rounded, backgroundColor: AppColors.actionGreen, iconColor: AppColors.success,
        title: 'تابع صحة أسنانك', subtitle: 'سجلاتك الطبية وتقاريرك في مكان واحد'),
    _OnboardingData(icon: Icons.notifications_active_rounded, backgroundColor: AppColors.actionAmber, iconColor: AppColors.warning,
        title: 'تذكيرات ومتابعة مستمرة', subtitle: 'لا تفوّت موعدك مع تنبيهات ذكية'),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToLogin() {
    StorageService.setHasSeenOnboarding(true);
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cardWhite,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  final d = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(width: 120, height: 120,
                            decoration: BoxDecoration(color: d.backgroundColor, borderRadius: BorderRadius.circular(28)),
                            child: Icon(d.icon, size: 56, color: d.iconColor)),
                        const SizedBox(height: 40),
                        Text(d.title, style: AppTextStyles.heading2, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        Text(d.subtitle, style: AppTextStyles.bodySecondary, textAlign: TextAlign.center),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                children: [
                  SmoothPageIndicator(
                    controller: _pageController, count: _pages.length,
                    effect: ExpandingDotsEffect(activeDotColor: AppColors.primary, dotColor: AppColors.surfaceGray,
                        dotHeight: 8, dotWidth: 8, expansionFactor: 3, spacing: 6),
                  ),
                  const SizedBox(height: 32),
                  CustomButton(
                    text: _currentPage == _pages.length - 1 ? 'ابدأ الآن ←' : 'التالي ←',
                    onPressed: () {
                      if (_currentPage < _pages.length - 1) {
                        _pageController.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOutCubic);
                      } else {
                        _goToLogin();
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  if (_currentPage < _pages.length - 1)
                    TextButton(onPressed: _goToLogin,
                        child: Text('تخطي', style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textSecondary)))
                  else
                    const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingData {
  final IconData icon;
  final Color backgroundColor, iconColor;
  final String title, subtitle;
  _OnboardingData({required this.icon, required this.backgroundColor, required this.iconColor, required this.title, required this.subtitle});
}
