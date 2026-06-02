import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../models/medicine_provider.dart';
import '../../widgets/common_widgets.dart';

class StockScreen extends StatelessWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MedicineProvider>();
    final medicines = provider.medicines;
    final lowStock  = provider.lowStockMedicines;

    return Scaffold(
      appBar: AppBar(
        title: Column(children: [
          const Text('Medicine Stock'),
          Text('دوا کا اسٹاک کا جائزہ',
              style: GoogleFonts.notoNastaliqUrdu(
                  fontSize: 11, color: AppColors.urduText)),
        ]),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        children: [
          // Low stock alert
          if (lowStock.isNotEmpty) ...[
            _LowStockAlert(count: lowStock.length),
            const SizedBox(height: 16),
          ],

          // Summary row
          Row(children: [
            Expanded(
                child: _SummaryTile(
                    label: 'Total\nMedicines',
                    value: '${medicines.length}',
                    icon: Icons.medication_outlined,
                    color: AppColors.primary)),
            const SizedBox(width: 10),
            Expanded(
                child: _SummaryTile(
                    label: 'Low\nStock',
                    value: '${lowStock.length}',
                    icon: Icons.warning_amber_outlined,
                    color: AppColors.danger)),
            const SizedBox(width: 10),
            Expanded(
                child: _SummaryTile(
                    label: 'Days\nAvg',
                    value: medicines.isEmpty
                        ? '0'
                        : '${(medicines.map((m) => m.daysRemaining).reduce((a, b) => a + b) / medicines.length).round()}',
                    icon: Icons.calendar_today_outlined,
                    color: AppColors.info)),
          ]),
          const SizedBox(height: 20),

          SectionHeader(
            title: 'All Medicines',
            urduTitle: 'تمام ادویات',
          ),
          const SizedBox(height: 10),

          ...medicines.map((m) => StockCard(
                medicine: m,
                onRestock: () => _showRestockDialog(context, m.name),
              )),

          if (medicines.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Text('No medicines in stock',
                    style: TextStyle(color: AppColors.textSecondary)),
              ),
            ),

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  void _showRestockDialog(BuildContext context, String name) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor:
            Theme.of(context).brightness == Brightness.dark
                ? AppColors.bgCard
                : Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: Text('Restock $name',
            style: Theme.of(context).textTheme.titleLarge),
        content: Text(
            'Would you like to mark a restock request for $name?',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Restock request sent for $name',
                    style: GoogleFonts.poppins(fontSize: 13)),
                backgroundColor: AppColors.success,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ));
            },
            child: const Text('Request Restock'),
          ),
        ],
      ),
    );
  }
}

class _LowStockAlert extends StatelessWidget {
  final int count;
  const _LowStockAlert({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.danger.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.danger.withOpacity(0.3)),
      ),
      child: Row(children: [
        const Icon(Icons.warning_amber_rounded,
            color: AppColors.danger, size: 24),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            Text('$count medicine${count > 1 ? 's' : ''} running low!',
                style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.danger)),
            Text('Please restock soon to avoid interruption.',
                style: GoogleFonts.poppins(
                    fontSize: 12, color: AppColors.textSecondary)),
          ]),
        ),
      ]),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;

  const _SummaryTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.bgCard : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.divider : Colors.grey.shade200,
        ),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 26),
        const SizedBox(height: 6),
        Text(value,
            style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: color)),
        Text(label,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
                fontSize: 11, color: AppColors.textSecondary)),
      ]),
    );
  }
}
