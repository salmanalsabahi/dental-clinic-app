import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class HealthCard extends StatelessWidget {
  final int appointmentCount;
  const HealthCard({super.key, this.appointmentCount = 0});

  @override
  Widget build(BuildContext context) {
    // Calculate health score based on appointments (more checkups = better score)
    final score = appointmentCount > 0 ? (0.5 + (appointmentCount * 0.1)).clamp(0.0, 1.0) : 0.5;
    final percentage = (score * 100).toInt();
    final status = percentage >= 80 ? 'ممتاز 🌟' : percentage >= 60 ? 'جيد 👍' : 'يحتاج متابعة ⚠️';

    return Container(
      width: double.infinity, padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.cardWhite, borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 15, offset: const Offset(0, 4))]),
      child: Column(children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('صحة أسنانك', style: AppTextStyles.caption),
            const SizedBox(height: 4),
            Text(status, style: AppTextStyles.heading3.copyWith(color: AppColors.primary)),
            const SizedBox(height: 4),
            Text('عدد الزيارات: $appointmentCount', style: AppTextStyles.caption),
          ])),
          CircularPercentIndicator(
            radius: 45, lineWidth: 8, percent: score,
            center: Text('$percentage%', style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
            progressColor: AppColors.primary, backgroundColor: AppColors.surfaceGray,
            circularStrokeCap: CircularStrokeCap.round, animation: true, animationDuration: 1200,
          ),
        ]),
        const SizedBox(height: 14),
        ClipRRect(borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: score, backgroundColor: AppColors.surfaceGray,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary), minHeight: 6)),
      ]),
    );
  }
}
