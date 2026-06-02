import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/medicine.dart';
import 'auth_service.dart';

/// All Firestore database operations for PillPing.
/// Collection structure:
///   users/{uid}
///   users/{uid}/medicines/{medicineId}
///   users/{uid}/doseHistory/{eventId}
///   users/{uid}/refillForecasts/{medicineId}
///   caregiverLinks/{linkId}   → { patientUid, caregiverUid, status }
class FirestoreService {
  static final _db = FirebaseFirestore.instance;

  static String get _uid => AuthService.uid!;

  // ────────────────────────────────────────────────────────────
  //  MEDICINES
  // ────────────────────────────────────────────────────────────

  /// Real-time stream of all medicines for current user
  static Stream<List<Medicine>> medicinesStream() {
    return _db
        .collection('users')
        .doc(_uid)
        .collection('medicines')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => Medicine.fromMap({...d.data(), 'id': d.id}))
            .toList());
  }

  /// Add a new medicine
  static Future<String> addMedicine(Medicine med) async {
    final ref = await _db
        .collection('users')
        .doc(_uid)
        .collection('medicines')
        .add({
      ...med.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    // Create initial restock forecast
    await _updateRefillForecast(ref.id, med);
    return ref.id;
  }

  /// Update existing medicine
  static Future<void> updateMedicine(Medicine med) async {
    await _db
        .collection('users')
        .doc(_uid)
        .collection('medicines')
        .doc(med.id)
        .update(med.toMap());
    await _updateRefillForecast(med.id, med);
  }

  /// Delete a medicine and its history
  static Future<void> deleteMedicine(String medicineId) async {
    final batch = _db.batch();
    batch.delete(_db
        .collection('users')
        .doc(_uid)
        .collection('medicines')
        .doc(medicineId));
    batch.delete(_db
        .collection('users')
        .doc(_uid)
        .collection('refillForecasts')
        .doc(medicineId));
    await batch.commit();
  }

  /// Update stock count only (called when dose is taken)
  static Future<void> updateStock(String medicineId, int newCount) async {
    await _db
        .collection('users')
        .doc(_uid)
        .collection('medicines')
        .doc(medicineId)
        .update({'currentStock': newCount});
  }

  // ────────────────────────────────────────────────────────────
  //  DOSE HISTORY
  // ────────────────────────────────────────────────────────────

  /// Log a dose event (taken / skipped / snoozed)
  static Future<void> logDoseEvent(DoseEvent event) async {
    await _db
        .collection('users')
        .doc(_uid)
        .collection('doseHistory')
        .add({
      'medicineId':    event.medicineId,
      'medicineName':  event.medicineName,
      'scheduledTime': Timestamp.fromDate(event.scheduledTime),
      'actionTime':    event.actionTime != null
          ? Timestamp.fromDate(event.actionTime!)
          : null,
      'status':        event.status.name, // 'taken' | 'skipped' | 'snoozed'
      'createdAt':     FieldValue.serverTimestamp(),
    });

    // If taken → decrement stock
    if (event.status == DoseStatus.taken) {
      final medDoc = await _db
          .collection('users')
          .doc(_uid)
          .collection('medicines')
          .doc(event.medicineId)
          .get();
      if (medDoc.exists) {
        final current = (medDoc.data()!['currentStock'] as int? ?? 0);
        final newCount = (current - 1).clamp(0, 999);
        await updateStock(event.medicineId, newCount);
        // Recalculate forecast
        final med = Medicine.fromMap({...medDoc.data()!, 'id': medDoc.id});
        await _updateRefillForecast(event.medicineId, med.copyWith(currentStock: newCount));
      }
    }

    // Notify caregivers if skipped (handled by Cloud Function in production,
    // here we just update a 'missedDoses' counter on the user doc)
    if (event.status == DoseStatus.skipped) {
      await _db.collection('users').doc(_uid).update({
        'consecutiveMissed': FieldValue.increment(1),
      });
    } else {
      await _db.collection('users').doc(_uid).update({
        'consecutiveMissed': 0,
      });
    }
  }

  /// Get dose history for last N days
  static Future<List<DoseEvent>> getDoseHistory({int days = 30}) async {
    final since = DateTime.now().subtract(Duration(days: days));
    final snap = await _db
        .collection('users')
        .doc(_uid)
        .collection('doseHistory')
        .where('scheduledTime',
            isGreaterThan: Timestamp.fromDate(since))
        .orderBy('scheduledTime', descending: true)
        .get();

    return snap.docs.map((d) {
      final data = d.data();
      return DoseEvent(
        id:            d.id,
        medicineId:    data['medicineId'],
        medicineName:  data['medicineName'],
        scheduledTime: (data['scheduledTime'] as Timestamp).toDate(),
        actionTime:    data['actionTime'] != null
            ? (data['actionTime'] as Timestamp).toDate()
            : null,
        status: DoseStatus.values.firstWhere(
            (s) => s.name == data['status'],
            orElse: () => DoseStatus.pending),
      );
    }).toList();
  }

  /// Calculate adherence percentage for last N days
  static Future<double> getAdherence({int days = 7}) async {
    final history = await getDoseHistory(days: days);
    if (history.isEmpty) return 0.0;
    final taken = history.where((e) => e.status == DoseStatus.taken).length;
    return taken / history.length;
  }

  // ────────────────────────────────────────────────────────────
  //  RESTOCK FORECAST
  // ────────────────────────────────────────────────────────────

  static Future<void> _updateRefillForecast(
      String medicineId, Medicine med) async {
    final daysLeft   = med.daysRemaining;
    final runOutDate = DateTime.now().add(Duration(days: daysLeft));
    // Estimate cost: average PKR 18 per tablet (placeholder — can integrate
    // pharmacy API later as mentioned in SRS section 4.3)
    final estimatedCost = med.currentStock * 18;

    await _db
        .collection('users')
        .doc(_uid)
        .collection('refillForecasts')
        .doc(medicineId)
        .set({
      'medicineId':     medicineId,
      'medicineName':   med.name,
      'currentStock':   med.currentStock,
      'daysRemaining':  daysLeft,
      'estimatedRunOut': Timestamp.fromDate(runOutDate),
      'estimatedCostPKR': estimatedCost,
      'isLowStock':     med.isLowStock,
      'updatedAt':      FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Stream of refill forecasts (for Stock screen)
  static Stream<List<Map<String, dynamic>>> refillForecastsStream() {
    return _db
        .collection('users')
        .doc(_uid)
        .collection('refillForecasts')
        .orderBy('daysRemaining')
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.data()).toList());
  }

  // ────────────────────────────────────────────────────────────
  //  CAREGIVER SYSTEM (Care Circle)
  // ────────────────────────────────────────────────────────────

  /// Patient invites a caregiver by phone/email
  static Future<CaregiverLinkResult> inviteCaregiver({
    required String patientUid,
    required String contactInfo, // phone or email
  }) async {
    try {
      // Check if user with this contact exists
      QuerySnapshot userQuery;
      if (contactInfo.contains('@')) {
        userQuery = await _db
            .collection('users')
            .where('email', isEqualTo: contactInfo.trim())
            .limit(1)
            .get();
      } else {
        userQuery = await _db
            .collection('users')
            .where('phone', isEqualTo: contactInfo.trim())
            .limit(1)
            .get();
      }

      if (userQuery.docs.isEmpty) {
        return CaregiverLinkResult.failure(
            'No PillPing user found with that contact. Ask them to sign up first.');
      }

      final caregiverUid = userQuery.docs.first.id;
      if (caregiverUid == patientUid) {
        return CaregiverLinkResult.failure('You cannot add yourself as caregiver.');
      }

      // Create the link
      await _db.collection('caregiverLinks').add({
        'patientUid':    patientUid,
        'caregiverUid':  caregiverUid,
        'status':        'pending',  // pending → accepted
        'createdAt':     FieldValue.serverTimestamp(),
      });

      return CaregiverLinkResult.success();
    } catch (e) {
      return CaregiverLinkResult.failure('Failed to send invite. Try again.');
    }
  }

  /// Accept a caregiver invitation
  static Future<void> acceptCaregiverInvite(String linkId) async {
    await _db.collection('caregiverLinks').doc(linkId).update({
      'status': 'accepted',
    });
  }

  /// Remove a caregiver (patient can remove at any time — SRS 4.4.4)
  static Future<void> removeCaregiver(String linkId) async {
    await _db.collection('caregiverLinks').doc(linkId).delete();
  }

  /// Stream of patients this caregiver monitors
  static Stream<List<Map<String, dynamic>>> patientsStream(
      String caregiverUid) {
    return _db
        .collection('caregiverLinks')
        .where('caregiverUid', isEqualTo: caregiverUid)
        .where('status', isEqualTo: 'accepted')
        .snapshots()
        .asyncMap((snap) async {
      final patients = <Map<String, dynamic>>[];
      for (final doc in snap.docs) {
        final patientUid = doc.data()['patientUid'] as String;
        final userDoc =
            await _db.collection('users').doc(patientUid).get();
        if (userDoc.exists) {
          patients.add({
            ...userDoc.data()!,
            'linkId': doc.id,
          });
        }
      }
      return patients;
    });
  }

  /// Get a specific patient's medicine list (for caregiver view)
  static Future<List<Medicine>> getPatientMedicines(
      String patientUid) async {
    final snap = await _db
        .collection('users')
        .doc(patientUid)
        .collection('medicines')
        .get();
    return snap.docs
        .map((d) => Medicine.fromMap({...d.data(), 'id': d.id}))
        .toList();
  }
}

// ── Result wrapper ──────────────────────────────────────────
class CaregiverLinkResult {
  final bool    success;
  final String? error;
  const CaregiverLinkResult._({required this.success, this.error});
  factory CaregiverLinkResult.success() =>
      const CaregiverLinkResult._(success: true);
  factory CaregiverLinkResult.failure(String error) =>
      CaregiverLinkResult._(success: false, error: error);
}
