import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/providers/auth_provider.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/custom_text_field.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _obscurePassword = true;
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_phoneController.text.trim().isEmpty) {
      _showError('يرجى إدخال رقم الجوال');
      return;
    }
    if (_passwordController.text.trim().isEmpty) {
      _showError('يرجى إدخال كلمة المرور');
      return;
    }

    setState(() => _isLoading = true);

    final error = await ref.read(authProvider.notifier).login(
      phone: _phoneController.text.trim(),
      password: _passwordController.text,
    );

    setState(() => _isLoading = false);

    if (error != null) {
      _showError(error);
    } else {
      if (mounted) context.go('/home');
    }
  }

  Future<void> _socialLogin(String provider) async {
    setState(() => _isLoading = true);

    final error = await ref.read(authProvider.notifier).socialLogin(provider);

    setState(() => _isLoading = false);

    if (error != null) {
      _showError(error);
    } else {
      if (mounted) context.go('/home');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.cairo(color: Colors.white), textDirection: TextDirection.rtl),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top teal gradient
            Container(
              width: double.infinity,
              height: screenHeight * 0.38,
              decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
              child: SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(width: 80, height: 80,
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), shape: BoxShape.circle),
                        child: Icon(Icons.medical_services_rounded, color: Colors.white, size: 40)),
                    const SizedBox(height: 16),
                    Text('Pearl Dental Care',
                        style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1)),
                    const SizedBox(height: 4),
                    Text('بيرل لطب الأسنان',
                        style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.9))),
                  ],
                ),
              ),
            ),
            // Bottom card
            Transform.translate(
              offset: const Offset(0, -30),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('مرحباً بعودتك 👋', style: AppTextStyles.heading2, textAlign: TextAlign.center),
                      const SizedBox(height: 4),
                      Text('سجل دخولك للمتابعة', style: AppTextStyles.bodySecondary, textAlign: TextAlign.center),
                      const SizedBox(height: 28),
                      CustomTextField(
                        controller: _phoneController,
                        hintText: 'رقم الجوال',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        prefix: Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Text('+967 ', style: GoogleFonts.cairo(fontSize: 14, color: AppColors.textSecondary)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: _passwordController,
                        hintText: 'كلمة المرور',
                        prefixIcon: Icons.lock_outline,
                        obscureText: _obscurePassword,
                        suffix: IconButton(
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              color: AppColors.textHint, size: 22),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(onPressed: () {},
                            child: Text('نسيت كلمة المرور؟', style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.primary))),
                      ),
                      const SizedBox(height: 16),
                      CustomButton(text: 'تسجيل الدخول', isLoading: _isLoading, onPressed: _login),
                      const SizedBox(height: 24),
                      Row(children: [
                        Expanded(child: Divider(color: AppColors.surfaceGray, thickness: 1)),
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text('أو', style: GoogleFonts.cairo(fontSize: 13, color: AppColors.textHint))),
                        Expanded(child: Divider(color: AppColors.surfaceGray, thickness: 1)),
                      ]),
                      const SizedBox(height: 20),
                      Row(children: [
                        Expanded(child: CustomButton(text: 'Google', type: CustomButtonType.outlined, icon: Icons.g_mobiledata_rounded, onPressed: () => _socialLogin('Google'))),
                        const SizedBox(width: 12),
                        Expanded(child: CustomButton(text: 'Facebook', type: CustomButtonType.outlined, icon: Icons.facebook_rounded, onPressed: () => _socialLogin('Facebook'))),
                      ]),
                      const SizedBox(height: 24),
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('ليس لديك حساب؟', style: AppTextStyles.bodySecondary),
                        TextButton(onPressed: () => context.push('/register'),
                            child: Text('سجل الآن', style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary))),
                      ]),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
