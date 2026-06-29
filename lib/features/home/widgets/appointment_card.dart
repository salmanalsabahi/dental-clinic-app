import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

import '../../../core/models/appointment_model.dart';

class AppointmentCard extends StatelessWidget {
  final AppointmentModel appointment;
  final VoidCallback? onCancel;

  const AppointmentCard({super.key, required this.appointment, this.onCancel});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 6))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('موعدك القادم 📅', style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
              child: Text(appointment.statusLabel, style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.white))),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          CircleAvatar(radius: 22, backgroundColor: Colors.white.withValues(alpha: 0.2),
              child: Text(appointment.doctorInitials, style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(appointment.doctorName, style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
            Container(margin: const EdgeInsets.only(top: 4), padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                child: Text(appointment.specialty, style: GoogleFonts.cairo(fontSize: 11, color: Colors.white))),
          ])),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          const Icon(Icons.access_time_rounded, color: Colors.white70, size: 16), const SizedBox(width: 6),
          Text('${appointment.date} • ${appointment.time} ${appointment.period}', style: GoogleFonts.cairo(fontSize: 13, color: Colors.white)),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          const Icon(Icons.location_on_outlined, color: Colors.white70, size: 16), const SizedBox(width: 6),
          Text(appointment.location, style: GoogleFonts.cairo(fontSize: 13, color: Colors.white.withValues(alpha: 0.7))),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: () {},
              style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white, width: 1),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 10)),
              child: Text('التفاصيل', style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)))),
          const SizedBox(width: 12),
          TextButton(onPressed: onCancel,
              child: Text('إلغاء', style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.red.shade200))),
        ]),
      ]),
    );
  }
}
