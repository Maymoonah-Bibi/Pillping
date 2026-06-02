import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../theme/app_theme.dart';
import '../../models/medicine.dart';
import '../../models/medicine_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../routes/app_routes.dart';

class AddMedicineScreen extends StatefulWidget {
  final bool prefillFromAR;
  const AddMedicineScreen({super.key, this.prefillFromAR = false});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _nameCtrl    = TextEditingController();
  final _dosageCtrl  = TextEditingController();
  final _notesCtrl   = TextEditingController();
  final _stockCtrl   = TextEditingController(text: '30');

  List<TimeOfDay> _times = [const TimeOfDay(hour: 8, minute: 0)];
  int _durationDays = 7;
  DoseFrequency _frequency = DoseFrequency.once;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.prefillFromAR) {
      // Pre-fill from AR scan result (placeholder)
      _nameCtrl.text  = 'Panadol 500mg';
      _dosageCtrl.text = '500mg (1 Tablet)';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dosageCtrl.dispose();
    _notesCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime(int index) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _times[index],
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _times[index] = picked);
    }
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final stock = int.tryParse(_stockCtrl.text) ?? 30;
    final med = Medicine(
      id: const Uuid().v4(),
      name: _nameCtrl.text.trim(),
      dosage: _dosageCtrl.text.trim(),
      instructions: _notesCtrl.text.trim(),
      times: _times,
      totalPills: stock,
      currentStock: stock,
      startDate: DateTime.now(),
      durationDays: _durationDays,
      frequency: _frequency,
    );

    context.read<MedicineProvider>().addMedicine(med);
    await Future.delayed(const Duration(milliseconds: 400));

    if (mounted) {
      setState(() => _isSaving = false);
      context.pop();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${med.name} added successfully!',
            style: GoogleFonts.poppins(fontSize: 13)),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PillPingAppBar(title: 'Add Medicine', showBack: true),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            // Bilingual instruction
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Column(children: [
                Text('Fill in the details below to add your medicine.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text('ادویات شامل کرنے کے لیے تفصیلات درج کریں۔',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.notoNastaliqUrdu(
                        fontSize: 13, color: AppColors.urduText)),
              ]),
            ),
            const SizedBox(height: 20),

            _BilingualField(
              label: 'Medicine Name',
              urdu: 'ادویات کا نام',
              child: TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  hintText: 'e.g., Panadol, Brufen',
                  prefixIcon: Icon(Icons.medication_outlined,
                      color: AppColors.primary),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Name is required' : null,
              ),
            ),
            const SizedBox(height: 16),

            _BilingualField(
              label: 'Dose',
              urdu: 'خوراک',
              child: TextFormField(
                controller: _dosageCtrl,
                decoration: const InputDecoration(
                  hintText: 'e.g., 1 tablet, 5ml',
                  prefixIcon: Icon(Icons.colorize_outlined,
                      color: AppColors.primary),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Dose is required' : null,
              ),
            ),
            const SizedBox(height: 16),

            // Dose times
            _BilingualField(
              label: 'Time(s)',
              urdu: 'وقت کا انتخاب کریں',
              child: Column(
                children: [
                  ..._times.asMap().entries.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GestureDetector(
                      onTap: () => _pickTime(e.key),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: Theme.of(context).inputDecorationTheme.fillColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.divider),
                        ),
                        child: Row(children: [
                          const Icon(Icons.access_time,
                              color: AppColors.primary, size: 18),
                          const SizedBox(width: 10),
                          Text(e.value.format(context),
                              style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500)),
                          const Spacer(),
                          if (_times.length > 1)
                            GestureDetector(
                              onTap: () => setState(
                                  () => _times.removeAt(e.key)),
                              child: const Icon(Icons.remove_circle_outline,
                                  color: AppColors.danger, size: 18),
                            ),
                        ]),
                      ),
                    ),
                  )),
                  if (_times.length < 4)
                    TextButton.icon(
                      onPressed: () =>
                          setState(() => _times.add(const TimeOfDay(hour: 12, minute: 0))),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add another time'),
                      style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Duration
            _BilingualField(
              label: 'Duration',
              urdu: 'دورانیہ',
              child: _DurationSelector(
                selected: _durationDays,
                onChanged: (d) => setState(() => _durationDays = d),
              ),
            ),
            const SizedBox(height: 16),

            // Stock count
            _BilingualField(
              label: 'Current Stock (Pills)',
              urdu: 'موجودہ گولیاں',
              child: TextFormField(
                controller: _stockCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'e.g., 30',
                  prefixIcon: Icon(Icons.inventory_2_outlined,
                      color: AppColors.primary),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Notes
            _BilingualField(
              label: 'Special Instructions (Optional)',
              urdu: 'خاص ہدایات (اگر کوئی ہوں)',
              child: TextFormField(
                controller: _notesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Any specific notes for this medicine?',
                ),
              ),
            ),
            const SizedBox(height: 28),

            // AR scan button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () =>
                    context.push('${AppRoutes.arScan}?fromAdd=true'),
                icon: const Icon(Icons.qr_code_scanner_outlined,
                    size: 20),
                label: const Text('Scan Medicine (AR)'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.accent,
                  side: const BorderSide(color: AppColors.accent),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: GoogleFonts.poppins(
                      fontSize: 15, fontWeight: FontWeight.w600),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Save button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.science_outlined, size: 20),
                label:
                    Text(_isSaving ? 'Saving...' : 'Add Manually'),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _BilingualField extends StatelessWidget {
  final String label, urdu;
  final Widget child;

  const _BilingualField({
    required this.label,
    required this.urdu,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text(label,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w600)),
        const Spacer(),
        Text(urdu,
            style: GoogleFonts.notoNastaliqUrdu(
                fontSize: 12, color: AppColors.urduText)),
      ]),
      const SizedBox(height: 6),
      child,
    ]);
  }
}

class _DurationSelector extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;

  const _DurationSelector(
      {required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final options = [3, 5, 7, 14, 30, -1];
    final labels  = ['3d', '5d', '7d', '14d', '30d', 'Ongoing'];

    return Wrap(
      spacing: 8,
      children: options.asMap().entries.map((e) {
        final isSelected = selected == e.value;
        return GestureDetector(
          onTap: () => onChanged(e.value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary
                  : AppColors.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.divider),
            ),
            child: Text(
              labels[e.key],
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: isSelected
                      ? FontWeight.w600
                      : FontWeight.w400,
                  color: isSelected
                      ? Colors.white
                      : AppColors.textSecondary),
            ),
          ),
        );
      }).toList(),
    );
  }
}
