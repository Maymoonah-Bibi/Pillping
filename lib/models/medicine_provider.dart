import 'package:flutter/material.dart';
import '../models/medicine.dart';

class MedicineProvider extends ChangeNotifier {
  List<Medicine> _medicines = Medicine.samples;
  List<DoseEvent> _doseHistory = [];

  List<Medicine> get medicines => _medicines;
  List<DoseEvent> get doseHistory => _doseHistory;

  List<Medicine> get todaysMedicines => _medicines;

  List<Medicine> get lowStockMedicines =>
      _medicines.where((m) => m.isLowStock).toList();

  double get todayAdherence {
    final todayEvents = _doseHistory.where((e) =>
        e.scheduledTime.day == DateTime.now().day).toList();
    if (todayEvents.isEmpty) return 0;
    final taken = todayEvents.where((e) => e.status == DoseStatus.taken).length;
    return taken / todayEvents.length;
  }

  void addMedicine(Medicine medicine) {
    _medicines.add(medicine);
    notifyListeners();
  }

  void updateMedicine(Medicine updated) {
    final idx = _medicines.indexWhere((m) => m.id == updated.id);
    if (idx != -1) {
      _medicines[idx] = updated;
      notifyListeners();
    }
  }

  void deleteMedicine(String id) {
    _medicines.removeWhere((m) => m.id == id);
    notifyListeners();
  }

  void markDose(String medicineId, DoseStatus status) {
    final med = _medicines.firstWhere((m) => m.id == medicineId);
    if (status == DoseStatus.taken) {
      final newStock = (med.currentStock - 1).clamp(0, med.totalPills);
      updateMedicine(med.copyWith(currentStock: newStock));
    }
    _doseHistory.add(DoseEvent(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      medicineId: medicineId,
      medicineName: med.name,
      scheduledTime: DateTime.now(),
      actionTime: DateTime.now(),
      status: status,
    ));
    notifyListeners();
  }

  void updateStock(String medicineId, int newCount) {
    final med = _medicines.firstWhere((m) => m.id == medicineId);
    updateMedicine(med.copyWith(currentStock: newCount));
  }
}
