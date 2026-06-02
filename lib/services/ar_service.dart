import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_service.dart';

/// AR Medicine Recognition using Google ML Kit Text Recognition.
///
/// SRS 4.5: AR Medicine Recognition
/// - Recognize medicine packaging via camera with ≥85% accuracy
/// - Auto-populate medicine entry form
/// - Store recognized images for accuracy improvement
class ARService {
  static final _textRecognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );
  static final _picker = ImagePicker();

  // ── Capture and scan medicine ───────────────────────────────
  static Future<ARScanResult> scanFromCamera() async {
    try {
      final photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 90,
        preferredCameraDevice: CameraDevice.rear,
      );
      if (photo == null) return ARScanResult.cancelled();

      return await _processImage(photo.path);
    } catch (e) {
      return ARScanResult.failure('Camera error: $e');
    }
  }

  static Future<ARScanResult> scanFromGallery() async {
    try {
      final photo = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      if (photo == null) return ARScanResult.cancelled();

      return await _processImage(photo.path);
    } catch (e) {
      return ARScanResult.failure('Gallery error: $e');
    }
  }

  // ── Process image with ML Kit ────────────────────────────────
  static Future<ARScanResult> _processImage(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognized = await _textRecognizer.processImage(inputImage);
      final fullText   = recognized.text;

      if (fullText.isEmpty) {
        return ARScanResult.failure(
            'No text found. Make sure the medicine label is clearly visible.');
      }

      // Parse medicine details from recognized text
      final parsed = _parseMedicineText(fullText);

      // Log scan to Firestore for accuracy improvement (SRS 4.5.3)
      await _logScan(imagePath, fullText, parsed);

      return ARScanResult.success(
        rawText:      fullText,
        medicineName: parsed['name'] ?? '',
        dosage:       parsed['dosage'] ?? '',
        expiryDate:   parsed['expiry'] ?? '',
        warnings:     parsed['warnings'] ?? [],
        confidence:   parsed['confidence'] as double? ?? 0.7,
      );
    } catch (e) {
      return ARScanResult.failure('Failed to process image: $e');
    }
  }

  // ── Parse medicine text using pattern matching ───────────────
  /// Extracts medicine name, dosage, expiry date, and warnings
  /// from OCR output. Handles common Pakistani medicine packaging.
  static Map<String, dynamic> _parseMedicineText(String text) {
    final lines = text.split('\n').map((l) => l.trim()).toList();

    String name    = '';
    String dosage  = '';
    String expiry  = '';
    List<String> warnings = [];
    double confidence = 0.6;

    for (final line in lines) {
      final lower = line.toLowerCase();

      // Medicine name — usually the largest text / first meaningful line
      if (name.isEmpty && line.length > 2 && line.length < 40 &&
          !lower.contains('mg') && !lower.contains('exp') &&
          !lower.contains('batch')) {
        name = _cleanText(line);
      }

      // Dosage — look for mg, ml, tablet, capsule patterns
      if (dosage.isEmpty) {
        final mgMatch = RegExp(r'(\d+\s*mg)', caseSensitive: false)
            .firstMatch(line);
        final mlMatch = RegExp(r'(\d+\s*ml)', caseSensitive: false)
            .firstMatch(line);
        if (mgMatch != null) {
          dosage = mgMatch.group(0)!;
          confidence += 0.1;
        } else if (mlMatch != null) {
          dosage = mlMatch.group(0)!;
          confidence += 0.1;
        }
      }

      // Expiry date — look for EXP, expiry, date patterns
      if (expiry.isEmpty) {
        final expMatch = RegExp(
          r'(?:exp|expiry|expiration)[:\s]*(\d{2}[/-]\d{4}|\d{2}[/-]\d{2}[/-]\d{4})',
          caseSensitive: false,
        ).firstMatch(line);
        if (expMatch != null) {
          expiry = expMatch.group(1)!;
          confidence += 0.1;
        }
        // Also check ISO format: 2025-08-30
        final isoMatch = RegExp(r'(\d{4}-\d{2}-\d{2})').firstMatch(line);
        if (isoMatch != null && expiry.isEmpty) {
          expiry = isoMatch.group(0)!;
        }
      }

      // Warnings
      if (lower.contains('warning') ||
          lower.contains('caution') ||
          lower.contains('do not') ||
          lower.contains('keep out') ||
          lower.contains('consult')) {
        warnings.add(_cleanText(line));
        confidence += 0.05;
      }
    }

    // If name contains dosage info, try to separate them
    if (name.isNotEmpty && dosage.isEmpty) {
      final mgInName = RegExp(r'(\d+\s*mg)', caseSensitive: false)
          .firstMatch(name);
      if (mgInName != null) {
        dosage = mgInName.group(0)!;
      }
    }

    return {
      'name':       name,
      'dosage':     dosage,
      'expiry':     expiry,
      'warnings':   warnings.take(4).toList(),
      'confidence': confidence.clamp(0.0, 1.0),
    };
  }

  static String _cleanText(String text) =>
      text.replaceAll(RegExp(r'[^\w\s\-\(\)\.\/]'), '').trim();

  // ── Log scan to Firestore (SRS 4.5.3) ────────────────────────
  static Future<void> _logScan(
    String imagePath,
    String rawText,
    Map<String, dynamic> parsed,
  ) async {
    try {
      final uid = AuthService.uid;
      if (uid == null) return;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('arScanLogs')
          .add({
        'rawText':      rawText,
        'parsedName':   parsed['name'],
        'parsedDosage': parsed['dosage'],
        'confidence':   parsed['confidence'],
        'scannedAt':    FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Non-critical — don't fail the scan if logging fails
    }
  }

  static void dispose() => _textRecognizer.close();
}

// ── Result wrapper ───────────────────────────────────────────
class ARScanResult {
  final ARScanStatus status;
  final String  rawText;
  final String  medicineName;
  final String  dosage;
  final String  expiryDate;
  final List<String> warnings;
  final double  confidence;
  final String? error;

  const ARScanResult._({
    required this.status,
    this.rawText       = '',
    this.medicineName  = '',
    this.dosage        = '',
    this.expiryDate    = '',
    this.warnings      = const [],
    this.confidence    = 0.0,
    this.error,
  });

  factory ARScanResult.success({
    required String rawText,
    required String medicineName,
    required String dosage,
    required String expiryDate,
    required List<String> warnings,
    required double confidence,
  }) => ARScanResult._(
        status:       ARScanStatus.success,
        rawText:      rawText,
        medicineName: medicineName,
        dosage:       dosage,
        expiryDate:   expiryDate,
        warnings:     warnings,
        confidence:   confidence,
      );

  factory ARScanResult.failure(String error) => ARScanResult._(
        status: ARScanStatus.failure,
        error:  error,
      );

  factory ARScanResult.cancelled() =>
      const ARScanResult._(status: ARScanStatus.cancelled);

  bool get isSuccess => status == ARScanStatus.success;
}

enum ARScanStatus { success, failure, cancelled }
