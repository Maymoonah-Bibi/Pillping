import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../models/medicine.dart';
import '../../models/medicine_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../routes/app_routes.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MedicineProvider>();
    final meds     = provider.todaysMedicines;

    return Scaffold(
      appBar: AppBar(
        title: const PillPingLogo(size: 36),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async => await Future.delayed(const Duration(seconds: 1)),
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          children: [
            // Adherence banner
            _AdherenceBanner(adherence: provider.todayAdherence),
            const SizedBox(height: 20),

            // Quick access
            const SectionHeader(title: 'Quick Access'),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: QuickAccessButton(
                  icon: Icons.add_circle_outline,
                  label: 'Add Medicine',
                  onTap: () => context.push(AppRoutes.addMedicine),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: QuickAccessButton(
                  icon: Icons.qr_code_scanner,
                  label: 'AR Scan',
                  onTap: () => context.push(AppRoutes.arScan),
                  iconColor: AppColors.accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: QuickAccessButton(
                  icon: Icons.smart_toy_outlined,
                  label: 'AI Assistant',
                  onTap: () => context.go(AppRoutes.assistant),
                  iconColor: AppColors.info,
                ),
              ),
            ]),
            const SizedBox(height: 24),

            // Today's medicines
            SectionHeader(
              title: "Today's Medicines",
              urduTitle: 'آج کی دوائیں',
              trailing: TextButton(
                onPressed: () => context.push(AppRoutes.doseHistory),
                child: Text('History',
                    style: GoogleFonts.poppins(
                        fontSize: 13, color: AppColors.primary)),
              ),
            ),
            const SizedBox(height: 10),

            if (meds.isEmpty)
              _EmptyMedicines(onAdd: () => context.push(AppRoutes.addMedicine))
            else
              ...meds.map((m) => MedicineCard(
                    medicine: m,
                    onTakeNow: () => _showDoseDialog(context, m, provider),
                  )),

            const SizedBox(height: 80),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.addMedicine),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Add Medicine',
            style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white)),
      ),
    );
  }

  void _showDoseDialog(
      BuildContext context, Medicine m, MedicineProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor:
          Theme.of(context).brightness == Brightness.dark
              ? AppColors.bgCard
              : Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 20),
          Text(m.name,
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(m.dosage,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          Row(children: [
            Expanded(
              child: _DoseButton(
                label: 'Take Now',
                urdu: 'ابھی لیں',
                icon: Icons.check_circle_outline,
                color: AppColors.success,
                onTap: () {
                  provider.markDose(m.id, DoseStatus.taken);
                  Navigator.pop(context);
                  _showConfirmSnack(context, '${m.name} marked as taken ✓');
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DoseButton(
                label: 'Skip',
                urdu: 'چھوڑیں',
                icon: Icons.cancel_outlined,
                color: AppColors.danger,
                onTap: () {
                  provider.markDose(m.id, DoseStatus.skipped);
                  Navigator.pop(context);
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DoseButton(
                label: 'Snooze',
                urdu: '15 منٹ',
                icon: Icons.snooze_outlined,
                color: AppColors.warning,
                onTap: () {
                  provider.markDose(m.id, DoseStatus.snoozed);
                  Navigator.pop(context);
                },
              ),
            ),
          ]),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }

  void _showConfirmSnack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.poppins(fontSize: 13)),
      backgroundColor: AppColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      duration: const Duration(seconds: 2),
    ));
  }
}

class _AdherenceBanner extends StatelessWidget {
  final double adherence;
  const _AdherenceBanner({required this.adherence});

  @override
  Widget build(BuildContext context) {
    final pct = (adherence * 100).round();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(children: [
        const Icon(Icons.health_and_safety_outlined,
            color: Colors.white, size: 36),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text("Today's Adherence",
                style: GoogleFonts.poppins(
                    fontSize: 12, color: Colors.white70)),
            Text('$pct%',
                style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: adherence,
                backgroundColor: Colors.white24,
                valueColor:
                    const AlwaysStoppedAnimation(Colors.white),
                minHeight: 4,
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _DoseButton extends StatelessWidget {
  final String label, urdu;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _DoseButton({
    required this.label,
    required this.urdu,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Column(children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 4),
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color)),
          Text(urdu,
              style: GoogleFonts.notoNastaliqUrdu(
                  fontSize: 10, color: color)),
        ]),
      ),
    );
  }
}

class _EmptyMedicines extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyMedicines({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(children: [
          Icon(Icons.medication_outlined,
              size: 64, color: AppColors.textSecondary.withOpacity(0.4)),
          const SizedBox(height: 16),
          Text('No medicines added yet',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Text('ابھی تک کوئی دوائی شامل نہیں',
              style: GoogleFonts.notoNastaliqUrdu(
                  fontSize: 13, color: AppColors.urduText)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add Your First Medicine'),
          ),
        ]),
      ),
    );
  }
}
