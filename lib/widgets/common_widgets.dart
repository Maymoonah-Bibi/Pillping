import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/medicine.dart';

// ─────────────────────────────────────────────
//  Section header with optional trailing action
// ─────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? urduTitle;
  final Widget? trailing;

  const SectionHeader({
    super.key,
    required this.title,
    this.urduTitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          if (urduTitle != null)
            Text(urduTitle!,
                style: GoogleFonts.notoNastaliqUrdu(
                    fontSize: 12, color: AppColors.urduText)),
        ]),
        if (trailing != null) trailing!,
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  Low-Stock Badge
// ─────────────────────────────────────────────
class LowStockBadge extends StatelessWidget {
  const LowStockBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.lowStock.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.lowStock.withOpacity(0.4)),
      ),
      child: Text('Low Stock!',
          style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.lowStock)),
    );
  }
}

// ─────────────────────────────────────────────
//  Status Badge (On-time / Missed / Low stock)
// ─────────────────────────────────────────────
enum CaregiverStatus { onTime, missed, lowStock }

class StatusBadge extends StatelessWidget {
  final CaregiverStatus status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color, urdu) = switch (status) {
      CaregiverStatus.onTime   => ('On-time',   AppColors.onTime,  'بر وقت'),
      CaregiverStatus.missed   => ('Missed',    AppColors.missed,  'چھوٹی بنی'),
      CaregiverStatus.lowStock => ('Low Stock', AppColors.warning, 'کم اسٹاک'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 11, fontWeight: FontWeight.w600, color: color)),
        const SizedBox(width: 4),
        Text('($urdu)',
            style: GoogleFonts.notoNastaliqUrdu(fontSize: 10, color: color)),
      ]),
    );
  }
}

// ─────────────────────────────────────────────
//  Medicine Card (Home screen)
// ─────────────────────────────────────────────
class MedicineCard extends StatelessWidget {
  final Medicine medicine;
  final VoidCallback onTakeNow;

  const MedicineCard({
    super.key,
    required this.medicine,
    required this.onTakeNow,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final time = medicine.times.isNotEmpty
        ? _formatTime(medicine.times.first)
        : '--:--';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.bgCard : AppColors.bgCardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.divider : Colors.grey.shade200,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(medicine.name,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(medicine.dosage,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: AppColors.textSecondary)),
                  ]),
            ),
            if (medicine.isLowStock) const LowStockBadge(),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Icon(Icons.alarm_outlined, size: 16, color: AppColors.primary),
            const SizedBox(width: 4),
            Text(time,
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary)),
            const Spacer(),
            Icon(Icons.medication_outlined,
                size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 4),
            Text(
              '${medicine.currentStock} / ${medicine.totalPills} Pills',
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: medicine.isLowStock
                      ? AppColors.lowStock
                      : AppColors.textSecondary),
            ),
          ]),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onTakeNow,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('Take Now',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ),
        ]),
      ),
    );
  }

  String _formatTime(TimeOfDay t) {
    final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final min  = t.minute.toString().padLeft(2, '0');
    final ampm = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$min $ampm';
  }
}

// ─────────────────────────────────────────────
//  Stock Progress Card
// ─────────────────────────────────────────────
class StockCard extends StatelessWidget {
  final Medicine medicine;
  final VoidCallback onRestock;

  const StockCard({super.key, required this.medicine, required this.onRestock});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pct = medicine.stockPercentage;
    final barColor = pct > 0.4
        ? AppColors.primary
        : pct > 0.2
        ? AppColors.warning
        : AppColors.danger;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.bgCard : AppColors.bgCardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.divider : Colors.grey.shade200,
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(medicine.name,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
          ),
          if (medicine.isLowStock)
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: AppColors.danger.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border:
                  Border.all(color: AppColors.danger.withOpacity(0.4))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.warning_amber_rounded,
                    size: 12, color: AppColors.danger),
                const SizedBox(width: 4),
                Text('کم اسٹاک',
                    style: GoogleFonts.notoNastaliqUrdu(
                        fontSize: 10, color: AppColors.danger)),
              ]),
            ),
        ]),
        const SizedBox(height: 4),
        Text(
          '${medicine.currentStock} / ${medicine.totalPills} گولیاں باقی',
          style: GoogleFonts.notoNastaliqUrdu(
              fontSize: 12, color: AppColors.urduText),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            backgroundColor:
            isDark ? AppColors.bgCardLight : Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation(barColor),
            minHeight: 6,
          ),
        ),
        const SizedBox(height: 10),
        Row(children: [
          Icon(Icons.calendar_today_outlined,
              size: 13, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            'دن باقی: ${medicine.daysRemaining} دن',
            style: GoogleFonts.notoNastaliqUrdu(
                fontSize: 11, color: AppColors.textSecondary),
          ),
          const Spacer(),
          Icon(Icons.attach_money, size: 13, color: AppColors.textSecondary),
          Text(
            'PKR ~${(medicine.currentStock * 18).round()}',
            style: GoogleFonts.poppins(
                fontSize: 11, color: AppColors.textSecondary),
          ),
        ]),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onRestock,
            icon: const Icon(Icons.qr_code_scanner_outlined, size: 16),
            label: const Text('اسٹاک بھرنے کی درخواست کریں'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              padding: const EdgeInsets.symmetric(vertical: 10),
              textStyle: GoogleFonts.notoNastaliqUrdu(fontSize: 13),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────
//  Quick Access Button (Home screen shortcuts)
// ─────────────────────────────────────────────
class QuickAccessButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;

  const QuickAccessButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
        const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: isDark ? AppColors.bgCardLight : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: isDark
                  ? AppColors.divider
                  : Colors.grey.shade200),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon,
              color: iconColor ?? AppColors.primary, size: 24),
          const SizedBox(height: 6),
          Text(label,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? AppColors.textPrimary
                      : AppColors.textDark)),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  PillPing custom app bar
// ─────────────────────────────────────────────
class PillPingAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBack;

  const PillPingAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showBack = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      automaticallyImplyLeading: showBack,
      actions: actions,
    );
  }
}

// ─────────────────────────────────────────────
//  PillPing Bell Logo — matches Figma design
// ─────────────────────────────────────────────
class PillPingLogo extends StatelessWidget {
  final double size;
  const PillPingLogo({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        // ✅ Green background matching Figma
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(size * 0.22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 2,
          )
        ],
      ),
      child: Icon(
        // ✅ Bell icon matching Figma
        Icons.notifications_outlined,
        size: size * 0.55,
        color: Colors.white,
      ),
    );
  }
}
