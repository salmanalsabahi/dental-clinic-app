import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/custom_button.dart';

class OtpScreen extends StatefulWidget {
  final String phone;
  const OtpScreen({super.key, required this.phone});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _otpController = TextEditingController();
  int _countdown = 45;
  Timer? _timer;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _countdown = 45;
    _canResend = false;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_countdown > 0) { _countdown--; }
          else { _canResend = true; timer.cancel(); }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void _verifyOtp() => context.go('/home');

  String get _formattedTime {
    final m = _countdown ~/ 60;
    final s = _countdown % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final maskedPhone = widget.phone.isNotEmpty
        ? '+967 ${widget.phone.substring(0, 3)} ***'
        : '+967 *** ***';

    return Scaffold(
      backgroundColor: AppColors.cardWhite,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0,
          leading: IconButton(onPressed: () => context.pop(),
              icon: Icon(Icons.arrow_forward_ios, color: AppColors.textPrimary, size: 20))),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(children: [
          const SizedBox(height: 20),
          Container(width: 80, height: 80, decoration: const BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle),
              child: const Icon(Icons.shield_outlined, color: Colors.white, size: 40)),
          const SizedBox(height: 24),
          Text('التحقق من رقم جوالك', style: AppTextStyles.heading2, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text('أدخل الرمز المرسل إلى $maskedPhone', style: AppTextStyles.bodySecondary, textAlign: TextAlign.center),
          const SizedBox(height: 36),
          Directionality(
            textDirection: TextDirection.ltr,
            child: PinCodeTextField(
              appContext: context, length: 6, controller: _otpController,
              keyboardType: TextInputType.number, animationType: AnimationType.scale,
              animationDuration: const Duration(milliseconds: 200),
              pinTheme: PinTheme(shape: PinCodeFieldShape.box, borderRadius: BorderRadius.circular(12),
                  fieldHeight: 50, fieldWidth: 45, activeColor: AppColors.primary, activeFillColor: AppColors.primary,
                  selectedColor: AppColors.primary, selectedFillColor: AppColors.surfaceGray,
                  inactiveColor: AppColors.surfaceGray, inactiveFillColor: AppColors.surfaceGray,
                  activeBorderWidth: 2, selectedBorderWidth: 2, inactiveBorderWidth: 0),
              enableActiveFill: true,
              textStyle: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              onCompleted: (_) => _verifyOtp(),
              onChanged: (_) {},
            ),
          ),
          const SizedBox(height: 24),
          if (!_canResend)
            Text('إعادة الإرسال خلال $_formattedTime', style: GoogleFonts.cairo(fontSize: 14, color: AppColors.textSecondary))
          else
            TextButton(onPressed: _startCountdown,
                child: Text('إعادة إرسال الرمز', style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary))),
          const SizedBox(height: 32),
          CustomButton(text: 'تأكيد الرمز', onPressed: _verifyOtp),
        ]),
      ),
    );
  }
}
