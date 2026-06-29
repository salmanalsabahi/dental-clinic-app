import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/providers/auth_provider.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/custom_text_field.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String _selectedGender = 'ذكر';
  bool _isLoading = false;

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _birthCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    _birthCtrl.dispose();
    super.dispose();
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.cairo(color: Colors.white), textDirection: TextDirection.rtl),
      backgroundColor: AppColors.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.cairo(color: Colors.white), textDirection: TextDirection.rtl),
      backgroundColor: AppColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  Future<void> _register() async {
    // Validation
    if (_nameCtrl.text.trim().isEmpty) { _showError('يرجى إدخال الاسم الكامل'); return; }
    if (_phoneCtrl.text.trim().isEmpty) { _showError('يرجى إدخال رقم الجوال'); return; }
    if (_phoneCtrl.text.trim().length < 9) { _showError('رقم الجوال يجب أن يكون 9 أرقام على الأقل'); return; }
    if (_passCtrl.text.isEmpty) { _showError('يرجى إدخال كلمة المرور'); return; }
    if (_passCtrl.text.length < 6) { _showError('كلمة المرور يجب أن تكون 6 أحرف على الأقل'); return; }
    if (_passCtrl.text != _confirmCtrl.text) { _showError('كلمة المرور غير متطابقة'); return; }

    setState(() => _isLoading = true);

    final error = await ref.read(authProvider.notifier).register(
      fullName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text,
      birthDate: _birthCtrl.text,
      gender: _selectedGender,
    );

    setState(() => _isLoading = false);

    if (error != null) {
      _showError(error);
    } else {
      _showSuccess('تم إنشاء الحساب بنجاح! 🎉');
      if (mounted) context.go('/home');
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context, initialDate: DateTime(2000),
      firstDate: DateTime(1940), lastDate: DateTime.now(),
      locale: const Locale('ar'),
      builder: (context, child) => Theme(data: Theme.of(context).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.primary)), child: child!),
    );
    if (picked != null) {
      _birthCtrl.text = '${picked.year}/${picked.month}/${picked.day}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity, height: 180,
            decoration: const BoxDecoration(gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40))),
            child: SafeArea(
              child: Column(children: [
                Align(alignment: Alignment.centerRight,
                    child: IconButton(onPressed: () => context.pop(),
                        icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20))),
                Text('إنشاء حساب جديد', style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
              ]),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                  Stack(children: [
                    CircleAvatar(radius: 40, backgroundColor: AppColors.surfaceGray,
                        child: Icon(Icons.person, size: 40, color: AppColors.textHint)),
                    Positioned(bottom: 0, left: 0,
                        child: Container(width: 28, height: 28,
                            decoration: const BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle),
                            child: const Icon(Icons.camera_alt, color: Colors.white, size: 14))),
                  ]),
                  const SizedBox(height: 24),
                  CustomTextField(controller: _nameCtrl, hintText: 'الاسم الكامل', prefixIcon: Icons.person_outline),
                  const SizedBox(height: 14),
                  CustomTextField(controller: _phoneCtrl, hintText: 'رقم الجوال', prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      prefix: Text('+967 ', style: GoogleFonts.cairo(fontSize: 14, color: AppColors.textSecondary))),
                  const SizedBox(height: 14),
                  CustomTextField(controller: _emailCtrl, hintText: 'البريد الإلكتروني (اختياري)', prefixIcon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
                  const SizedBox(height: 14),
                  CustomTextField(controller: _passCtrl, hintText: 'كلمة المرور', prefixIcon: Icons.lock_outline,
                      obscureText: _obscurePassword,
                      suffix: IconButton(onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.textHint, size: 22))),
                  const SizedBox(height: 14),
                  CustomTextField(controller: _confirmCtrl, hintText: 'تأكيد كلمة المرور', prefixIcon: Icons.lock_outline,
                      obscureText: _obscureConfirm,
                      suffix: IconButton(onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                          icon: Icon(_obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.textHint, size: 22))),
                  const SizedBox(height: 14),
                  CustomTextField(controller: _birthCtrl, hintText: 'تاريخ الميلاد', prefixIcon: Icons.calendar_today_outlined, readOnly: true, onTap: _selectDate),
                  const SizedBox(height: 20),
                  // Gender
                  Row(children: [
                    Expanded(child: GestureDetector(onTap: () => setState(() => _selectedGender = 'ذكر'),
                        child: Container(height: 48,
                            decoration: BoxDecoration(gradient: _selectedGender == 'ذكر' ? AppColors.primaryGradient : null,
                                color: _selectedGender != 'ذكر' ? AppColors.surfaceGray : null, borderRadius: BorderRadius.circular(14)),
                            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Icon(Icons.male, color: _selectedGender == 'ذكر' ? Colors.white : AppColors.textSecondary, size: 20),
                              const SizedBox(width: 6),
                              Text('ذكر', style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600,
                                  color: _selectedGender == 'ذكر' ? Colors.white : AppColors.textSecondary)),
                            ])))),
                    const SizedBox(width: 12),
                    Expanded(child: GestureDetector(onTap: () => setState(() => _selectedGender = 'أنثى'),
                        child: Container(height: 48,
                            decoration: BoxDecoration(gradient: _selectedGender == 'أنثى' ? AppColors.primaryGradient : null,
                                color: _selectedGender != 'أنثى' ? AppColors.surfaceGray : null, borderRadius: BorderRadius.circular(14)),
                            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Icon(Icons.female, color: _selectedGender == 'أنثى' ? Colors.white : AppColors.textSecondary, size: 20),
                              const SizedBox(width: 6),
                              Text('أنثى', style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600,
                                  color: _selectedGender == 'أنثى' ? Colors.white : AppColors.textSecondary)),
                            ])))),
                  ]),
                  const SizedBox(height: 28),
                  CustomButton(text: 'إنشاء الحساب', isLoading: _isLoading, onPressed: _register),
                  const SizedBox(height: 20),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('لديك حساب؟', style: AppTextStyles.bodySecondary),
                    TextButton(onPressed: () => context.go('/login'),
                        child: Text('سجل دخولك', style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary))),
                  ]),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
