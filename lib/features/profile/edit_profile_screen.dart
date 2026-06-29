import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/providers/auth_provider.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/custom_text_field.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _birthCtrl;
  late String _gender;
  bool _isLoading = false;
  bool _changePassword = false;
  final _oldPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user!;
    _nameCtrl = TextEditingController(text: user.fullName);
    _phoneCtrl = TextEditingController(text: user.phone);
    _emailCtrl = TextEditingController(text: user.email);
    _birthCtrl = TextEditingController(text: user.birthDate);
    _gender = user.gender;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _birthCtrl.dispose();
    _oldPassCtrl.dispose();
    _newPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) { _showMsg('يرجى إدخال الاسم', isError: true); return; }
    if (_phoneCtrl.text.trim().isEmpty) { _showMsg('يرجى إدخال رقم الجوال', isError: true); return; }

    setState(() => _isLoading = true);

    final user = ref.read(authProvider).user!;
    var updated = user.copyWith(
      fullName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      birthDate: _birthCtrl.text,
      gender: _gender,
    );

    if (_changePassword && _newPassCtrl.text.isNotEmpty) {
      if (_oldPassCtrl.text != user.password) {
        setState(() => _isLoading = false);
        _showMsg('كلمة المرور القديمة غير صحيحة', isError: true);
        return;
      }
      if (_newPassCtrl.text.length < 6) {
        setState(() => _isLoading = false);
        _showMsg('كلمة المرور الجديدة يجب أن تكون 6 أحرف على الأقل', isError: true);
        return;
      }
      updated = updated.copyWith(password: _newPassCtrl.text);
    }

    await ref.read(authProvider.notifier).updateProfile(updated);
    setState(() => _isLoading = false);
    _showMsg('تم حفظ التعديلات بنجاح ✅');
    if (mounted) context.pop();
  }

  void _showMsg(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.cairo(color: Colors.white), textDirection: TextDirection.rtl),
      backgroundColor: isError ? AppColors.error : AppColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(context: context, initialDate: DateTime(2000),
        firstDate: DateTime(1940), lastDate: DateTime.now(), locale: const Locale('ar'),
        builder: (c, child) => Theme(data: Theme.of(c).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.primary)), child: child!));
    if (picked != null) _birthCtrl.text = '${picked.year}/${picked.month}/${picked.day}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20)),
        title: Text('تعديل المعلومات', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Avatar
          Center(child: Stack(children: [
            CircleAvatar(radius: 44, backgroundColor: AppColors.gold,
                child: Text(ref.watch(authProvider).user?.initials ?? '', style: GoogleFonts.cairo(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white))),
            Positioned(bottom: 0, left: 0, child: Container(width: 30, height: 30,
                decoration: const BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle),
                child: const Icon(Icons.camera_alt, color: Colors.white, size: 15))),
          ])),
          const SizedBox(height: 24),

          Text('المعلومات الأساسية', style: AppTextStyles.heading3),
          const SizedBox(height: 14),

          CustomTextField(controller: _nameCtrl, hintText: 'الاسم الكامل', prefixIcon: Icons.person_outline),
          const SizedBox(height: 14),
          CustomTextField(controller: _phoneCtrl, hintText: 'رقم الجوال', prefixIcon: Icons.phone_outlined, keyboardType: TextInputType.phone),
          const SizedBox(height: 14),
          CustomTextField(controller: _emailCtrl, hintText: 'البريد الإلكتروني', prefixIcon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 14),
          CustomTextField(controller: _birthCtrl, hintText: 'تاريخ الميلاد', prefixIcon: Icons.calendar_today_outlined, readOnly: true, onTap: _selectDate),
          const SizedBox(height: 14),

          // Gender
          Row(children: [
            Expanded(child: GestureDetector(onTap: () => setState(() => _gender = 'ذكر'),
                child: Container(height: 48,
                    decoration: BoxDecoration(gradient: _gender == 'ذكر' ? AppColors.primaryGradient : null,
                        color: _gender != 'ذكر' ? AppColors.surfaceGray : null, borderRadius: BorderRadius.circular(14)),
                    child: Center(child: Text('ذكر', style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600,
                        color: _gender == 'ذكر' ? Colors.white : AppColors.textSecondary)))))),
            const SizedBox(width: 12),
            Expanded(child: GestureDetector(onTap: () => setState(() => _gender = 'أنثى'),
                child: Container(height: 48,
                    decoration: BoxDecoration(gradient: _gender == 'أنثى' ? AppColors.primaryGradient : null,
                        color: _gender != 'أنثى' ? AppColors.surfaceGray : null, borderRadius: BorderRadius.circular(14)),
                    child: Center(child: Text('أنثى', style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600,
                        color: _gender == 'أنثى' ? Colors.white : AppColors.textSecondary)))))),
          ]),
          const SizedBox(height: 24),

          // Change password toggle
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('تغيير كلمة المرور', style: AppTextStyles.heading3),
            Switch(value: _changePassword, onChanged: (v) => setState(() => _changePassword = v), activeTrackColor: AppColors.primary),
          ]),

          if (_changePassword) ...[
            const SizedBox(height: 14),
            CustomTextField(controller: _oldPassCtrl, hintText: 'كلمة المرور الحالية', prefixIcon: Icons.lock_outline, obscureText: true),
            const SizedBox(height: 14),
            CustomTextField(controller: _newPassCtrl, hintText: 'كلمة المرور الجديدة', prefixIcon: Icons.lock_outline, obscureText: true),
          ],

          const SizedBox(height: 32),
          CustomButton(text: 'حفظ التعديلات', isLoading: _isLoading, onPressed: _save),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }
}
