import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/models/appointment_model.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/appointments_provider.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/custom_text_field.dart';

class BookAppointmentScreen extends ConsumerStatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  ConsumerState<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends ConsumerState<BookAppointmentScreen> {
  int _selectedDateIndex = 0;
  String _selectedPeriod = 'صباحاً';
  int _selectedTimeIndex = 0;
  int _selectedServiceIndex = 0;
  String _selectedPaymentMethod = 'الكريمي';

  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _detailsCtrl;

  final List<String> _services = ['تنظيف الأسنان', 'تبييض الأسنان', 'تقويم الأسنان', 'حشوات تجميلية', 'زراعة الأسنان', 'علاج العصب', 'ابتسامة هوليوود'];
  final List<String> _morningTimes = ['9:00', '9:30', '10:00', '10:30', '11:00'];
  final List<String> _eveningTimes = ['1:00', '1:30', '2:00', '3:00', '3:30', '4:00'];
  
  final List<Map<String, dynamic>> _paymentMethods = [
    {'name': 'الكريمي', 'icon': Icons.account_balance_wallet_outlined},
    {'name': 'بنك التضامن', 'icon': Icons.account_balance_outlined},
    {'name': 'جوالي', 'icon': Icons.phone_android_rounded},
    {'name': 'موبايل موني', 'icon': Icons.payments_outlined},
    {'name': 'كاش', 'icon': Icons.money_outlined},
  ];

  List<Map<String, String>> get _dates {
    final now = DateTime.now();
    final days = ['الاثنين','الثلاثاء','الأربعاء','الخميس','الجمعة','السبت','الأحد'];
    final months = ['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'];
    return List.generate(7, (i) {
      final d = now.add(Duration(days: i + 1));
      return {'day': '${d.day}', 'weekday': days[d.weekday - 1], 'full': '${d.day} ${months[d.month - 1]} ${d.year}'};
    });
  }

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    _nameCtrl = TextEditingController(text: user?.fullName ?? '');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '');
    _detailsCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _detailsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20)),
        title: Text('حجز استشارة', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          
          // 1. Customer Info
          _buildStepHeader(1, 'معلومات المريض'),
          const SizedBox(height: 12),
          CustomTextField(controller: _nameCtrl, hintText: 'الاسم الكامل', prefixIcon: Icons.person_outline),
          const SizedBox(height: 12),
          CustomTextField(controller: _phoneCtrl, hintText: 'رقم الجوال', prefixIcon: Icons.phone_outlined, keyboardType: TextInputType.phone),
          const SizedBox(height: 28),

          // 2. Service Selection
          _buildStepHeader(2, 'الخدمة المطلوبة'),
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 10, children: _services.asMap().entries.map((e) {
            final sel = _selectedServiceIndex == e.key;
            return GestureDetector(
              onTap: () => setState(() => _selectedServiceIndex = e.key),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  gradient: sel ? AppColors.primaryGradient : null, 
                  color: sel ? null : AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(14), 
                  border: sel ? null : Border.all(color: AppColors.surfaceGray)
                ),
                child: Text(e.value, style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600, color: sel ? Colors.white : AppColors.textPrimary)),
              ),
            );
          }).toList()),
          const SizedBox(height: 28),

          // 3. Date & Time
          _buildStepHeader(3, 'الوقت والتاريخ'),
          const SizedBox(height: 12),
          SizedBox(
            height: 85, 
            child: ListView.builder(
              scrollDirection: Axis.horizontal, 
              itemCount: _dates.length,
              itemBuilder: (c, i) {
                final sel = _selectedDateIndex == i;
                final date = _dates[i];
                return GestureDetector(
                  onTap: () => setState(() => _selectedDateIndex = i),
                  child: Container(
                    width: 65, margin: const EdgeInsets.only(left: 12),
                    decoration: BoxDecoration(
                      gradient: sel ? AppColors.primaryGradient : null, 
                      color: sel ? null : AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(16), 
                      border: sel ? null : Border.all(color: AppColors.surfaceGray)
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center, 
                      children: [
                        Text(date['weekday']!, style: GoogleFonts.cairo(fontSize: 11, color: sel ? Colors.white70 : AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        Text(date['day']!, style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.bold, color: sel ? Colors.white : AppColors.textPrimary)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: _periodChip('صباحاً', Icons.wb_sunny_outlined)),
            const SizedBox(width: 12),
            Expanded(child: _periodChip('مساءً', Icons.nightlight_round)),
          ]),
          const SizedBox(height: 16),
          Wrap(spacing: 10, runSpacing: 10, children: (_selectedPeriod == 'صباحاً' ? _morningTimes : _eveningTimes).asMap().entries.map((e) {
            final sel = _selectedTimeIndex == e.key;
            return GestureDetector(
              onTap: () => setState(() => _selectedTimeIndex = e.key),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  gradient: sel ? AppColors.primaryGradient : null, 
                  color: sel ? null : AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(14), 
                  border: sel ? null : Border.all(color: AppColors.surfaceGray)
                ),
                child: Text(e.value, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: sel ? Colors.white : AppColors.textPrimary)),
              ),
            );
          }).toList()),
          const SizedBox(height: 28),

          // 4. Details
          _buildStepHeader(4, 'التفاصيل (اختياري)'),
          const SizedBox(height: 12),
          CustomTextField(
            controller: _detailsCtrl, 
            hintText: 'أضف أي تفاصيل أو أوجاع تعاني منها...', 
            maxLines: 3,
          ),
          const SizedBox(height: 28),

          // 5. Payment
          _buildStepHeader(5, 'الدفع والتأكيد'),
          const SizedBox(height: 4),
          Text('يرجى اختيار طريقة الدفع لتأكيد الحجز، سيُطلب منك تحويل رسوم الكشفية الأولية.', style: GoogleFonts.cairo(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 10, children: _paymentMethods.map((pm) {
            final sel = _selectedPaymentMethod == pm['name'];
            return GestureDetector(
              onTap: () => setState(() => _selectedPaymentMethod = pm['name'] as String),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: sel ? AppColors.actionTeal : AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(14), 
                  border: Border.all(color: sel ? AppColors.primary : AppColors.surfaceGray)
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(pm['icon'] as IconData, size: 18, color: sel ? AppColors.primary : AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Text(pm['name'] as String, style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.bold, color: sel ? AppColors.primary : AppColors.textPrimary)),
                  ],
                ),
              ),
            );
          }).toList()),
          const SizedBox(height: 40),

          // Submit
          CustomButton(
            text: 'تأكيد ودفع عبر $_selectedPaymentMethod', 
            onPressed: _confirmBooking,
            icon: Icons.check_circle_outline,
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _buildStepHeader(int step, String title) {
    return Row(
      children: [
        Container(
          width: 24, height: 24,
          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
          child: Center(child: Text('$step', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white))),
        ),
        const SizedBox(width: 10),
        Text(title, style: AppTextStyles.heading2),
      ],
    );
  }

  Widget _periodChip(String label, IconData icon) {
    final sel = _selectedPeriod == label;
    return GestureDetector(
      onTap: () => setState(() { _selectedPeriod = label; _selectedTimeIndex = 0; }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient: sel ? AppColors.primaryGradient : null, 
          color: sel ? null : AppColors.cardWhite,
          borderRadius: BorderRadius.circular(14), 
          border: sel ? null : Border.all(color: AppColors.surfaceGray)
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: sel ? Colors.white : AppColors.textSecondary), 
            const SizedBox(width: 8),
            Text(label, style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold, color: sel ? Colors.white : AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  void _confirmBooking() {
    if (_nameCtrl.text.isEmpty || _phoneCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('يرجى إدخال اسمك ورقم هاتفك', style: GoogleFonts.cairo(color: Colors.white), textDirection: TextDirection.rtl),
        backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating,
      ));
      return;
    }

    final user = ref.read(authProvider).user;
    if (user != null) {
      final times = _selectedPeriod == 'صباحاً' ? _morningTimes : _eveningTimes;
      final date = _dates[_selectedDateIndex];

      final apt = AppointmentModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        doctorName: 'د. شذى اليزيدي',
        specialty: _services[_selectedServiceIndex],
        date: date['full']!,
        time: times[_selectedTimeIndex],
        period: _selectedPeriod,
        userId: user.id,
      );

      ref.read(userAppointmentsProvider(user.id).notifier).addAppointment(apt);
    }

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: AppColors.cardWhite, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.surfaceGray, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 24),
          
          Container(
            width: 70, height: 70, 
            decoration: BoxDecoration(color: AppColors.actionGreen, shape: BoxShape.circle),
            child: const Icon(Icons.check_circle, color: AppColors.success, size: 40),
          ),
          const SizedBox(height: 16),
          
          Text('تم استلام طلبك! ✅', style: AppTextStyles.heading2, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.surfaceGray, borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                Text('لتأكيد الحجز نهائياً، يرجى تحويل رسوم الكشفية عبر محفظة أو بنك:', 
                  style: GoogleFonts.cairo(fontSize: 13, color: AppColors.textSecondary), textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(_selectedPaymentMethod, style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
                const SizedBox(height: 8),
                Text('رقم الحساب: 123456789', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          Text('شكراً لاختيارك مركز الدكتورة شذى اليزيدي.', style: GoogleFonts.cairo(fontSize: 14, color: AppColors.textPrimary)),
          
          const SizedBox(height: 32),
          CustomButton(text: 'العودة للرئيسية', onPressed: () { Navigator.pop(context); context.go('/home'); }),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }
}
