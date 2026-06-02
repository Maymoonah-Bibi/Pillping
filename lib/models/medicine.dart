import 'package:flutter/material.dart';

enum DoseFrequency { once, twice, thrice, custom }
enum DoseStatus    { pending, taken, skipped, snoozed }

class Medicine {
  final String  id;
  final String  name;
  final String  dosage;         // e.g. "500mg (1 tablet)"
  final String  instructions;   // special notes
  final List<TimeOfDay> times;  // dose times per day
  final int     totalPills;
  final int     currentStock;
  final DateTime startDate;
  final int     durationDays;   // -1 = ongoing
  final DoseFrequency frequency;
  final String? imagePath;      // from AR scan

  const Medicine({
    required this.id,
    required this.name,
    required this.dosage,
    this.instructions = '',
    required this.times,
    required this.totalPills,
    required this.currentStock,
    required this.startDate,
    this.durationDays = -1,
    this.frequency = DoseFrequency.once,
    this.imagePath,
  });

  bool get isLowStock => currentStock <= (totalPills * 0.2).ceil();

  int get daysRemaining {
    if (times.isEmpty || dosage.isEmpty) return 0;
    final dailyDoses = times.length;
    return (currentStock / dailyDoses).floor();
  }

  DateTime get estimatedRunOut =>
      DateTime.now().add(Duration(days: daysRemaining));

  double get stockPercentage =>
      totalPills > 0 ? (currentStock / totalPills).clamp(0.0, 1.0) : 0.0;

  Medicine copyWith({int? currentStock, String? instructions}) => Medicine(
    id: id,
    name: name,
    dosage: dosage,
    instructions: instructions ?? this.instructions,
    times: times,
    totalPills: totalPills,
    currentStock: currentStock ?? this.currentStock,
    startDate: startDate,
    durationDays: durationDays,
    frequency: frequency,
    imagePath: imagePath,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'dosage': dosage,
    'instructions': instructions,
    'times': times.map((t) => '${t.hour}:${t.minute}').toList(),
    'totalPills': totalPills,
    'currentStock': currentStock,
    'startDate': startDate.toIso8601String(),
    'durationDays': durationDays,
    'frequency': frequency.index,
    'imagePath': imagePath,
  };

  factory Medicine.fromMap(Map<String, dynamic> m) => Medicine(
    id: m['id'],
    name: m['name'],
    dosage: m['dosage'],
    instructions: m['instructions'] ?? '',
    times: (m['times'] as List).map((t) {
      final parts = (t as String).split(':');
      return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }).toList(),
    totalPills: m['totalPills'],
    currentStock: m['currentStock'],
    startDate: DateTime.parse(m['startDate']),
    durationDays: m['durationDays'] ?? -1,
    frequency: DoseFrequency.values[m['frequency'] ?? 0],
    imagePath: m['imagePath'],
  );

  // Sample data for UI development
  static List<Medicine> get samples => [
    Medicine(
      id: '1',
      name: 'Panadol Extra',
      dosage: '500mg (2 tablets)',
      times: [TimeOfDay(hour: 8, minute: 0)],
      totalPills: 30,
      currentStock: 10,
      startDate: DateTime.now().subtract(const Duration(days: 10)),
    ),
    Medicine(
      id: '2',
      name: 'Amoxil',
      dosage: '250mg (1 capsule)',
      times: [TimeOfDay(hour: 14, minute: 0)],
      totalPills: 20,
      currentStock: 5,
      startDate: DateTime.now().subtract(const Duration(days: 5)),
    ),
    Medicine(
      id: '3',
      name: 'Brufen',
      dosage: '400mg (1 tablet)',
      times: [TimeOfDay(hour: 20, minute: 0)],
      totalPills: 60,
      currentStock: 18,
      startDate: DateTime.now().subtract(const Duration(days: 3)),
    ),
    Medicine(
      id: '4',
      name: 'Nexum',
      dosage: '20mg (1 tablet)',
      times: [TimeOfDay(hour: 9, minute: 0)],
      totalPills: 30,
      currentStock: 3,
      startDate: DateTime.now().subtract(const Duration(days: 7)),
    ),
  ];
}

class DoseEvent {
  final String    id;
  final String    medicineId;
  final String    medicineName;
  final DateTime  scheduledTime;
  final DateTime? actionTime;
  final DoseStatus status;

  const DoseEvent({
    required this.id,
    required this.medicineId,
    required this.medicineName,
    required this.scheduledTime,
    this.actionTime,
    required this.status,
  });
}
