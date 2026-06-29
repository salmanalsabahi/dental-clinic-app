import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/custom_text_field.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_firstNameCtrl.text.isEmpty || _messageCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('يرجى تعبئة الحقول المطلوبة (الاسم والرسالة)', style: GoogleFonts.cairo(color: Colors.white)),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }

    setState(() => _isLoading = true);

    // Simulate sending message
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _isLoading = false);
      
      _firstNameCtrl.clear();
      _lastNameCtrl.clear();
      _emailCtrl.clear();
      _phoneCtrl.clear();
      _messageCtrl.clear();

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('تم إرسال رسالتك بنجاح! شكراً لتواصلك معنا ✅', style: GoogleFonts.cairo(color: Colors.white)),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20)),
        title: Text('اتصل بنا', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 70, height: 70,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), shape: BoxShape.circle),
                    child: const Icon(Icons.support_agent_rounded, color: Colors.white, size: 36),
                  ),
                  const SizedBox(height: 16),
                  Text('نحن هنا للإجابة على استفساراتك', style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white), textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text('وتلبية احتياجاتك، تواصل معنا الآن.', style: GoogleFonts.cairo(fontSize: 14, color: Colors.white.withValues(alpha: 0.8)), textAlign: TextAlign.center),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info Cards
                  _buildContactCard(Icons.location_on_outlined, 'موقعنا', 'صنعاء - شارع حدة'),
                  const SizedBox(height: 12),
                  _buildContactCard(Icons.phone_outlined, 'رقم الهاتف', '77777777777777'),
                  const SizedBox(height: 12),
                  _buildContactCard(Icons.access_time_outlined, 'أوقات العمل', 'من 8 صباحاً حتى 8 مساءً'),
                  
                  const SizedBox(height: 32),
                  
                  // Form
                  Row(
                    children: [
                      const Icon(Icons.mail_outline, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Text('أرسل لنا رسالة', style: AppTextStyles.heading2),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(child: CustomTextField(controller: _firstNameCtrl, hintText: 'الاسم الأول')),
                      const SizedBox(width: 12),
                      Expanded(child: CustomTextField(controller: _lastNameCtrl, hintText: 'اسم العائلة')),
                    ],
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(controller: _emailCtrl, hintText: 'البريد الإلكتروني', keyboardType: TextInputType.emailAddress),
                  const SizedBox(height: 14),
                  CustomTextField(controller: _phoneCtrl, hintText: 'رقم الهاتف', keyboardType: TextInputType.phone),
                  const SizedBox(height: 14),
                  CustomTextField(
                    controller: _messageCtrl,
                    hintText: 'كيف يمكننا مساعدتك؟ (الرسالة)',
                    maxLines: 4,
                  ),
                  
                  const SizedBox(height: 24),
                  
                  CustomButton(
                    text: 'إرسال الرسالة',
                    isLoading: _isLoading,
                    icon: Icons.send_rounded,
                    onPressed: _sendMessage,
                  ),
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.cairo(fontSize: 12, color: AppColors.textHint)),
                Text(subtitle, style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
