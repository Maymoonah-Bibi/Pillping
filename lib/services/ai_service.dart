import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Handles all AI Assistant API calls.
///
/// SRS 4.1: AI Virtual and Voice Assistant
/// - Responds in English and basic Urdu
/// - Provides guidance on missed doses, side effects, interactions
/// - All responses include medical disclaimer
/// - Logs frequent queries for admin review
///
/// Two modes:
/// 1. ONLINE  → calls Claude/Gemini API (configurable)
/// 2. OFFLINE → returns pre-built responses from local knowledge base
class AIService {
  // ── Configuration ───────────────────────────────────────────
  // Use Anthropic Claude API (as per project's AI integration choice)
  // Replace with Dialogflow endpoint if preferred
  static const _apiUrl =
      'https://api.anthropic.com/v1/messages';

  // ⚠️  In production: store this in a secure backend env variable,
  //     NEVER hardcode API keys in mobile apps.
  //     Use a Firebase Cloud Function as a proxy instead.
  static const _apiKey = 'YOUR_ANTHROPIC_API_KEY'; // Replace

  static const _systemPrompt = '''
You are PillPing AI Assistant, a helpful medication management assistant for Pakistani patients.

Your role:
- Help users understand their medications (dosage, side effects, interactions)
- Guide on missed dose situations
- Explain restock and reminder features
- Respond in the user's preferred language (English or Urdu)
- Keep responses concise and clear for elderly users

CRITICAL RULES:
1. ALWAYS end responses with: "⚕️ Consult your doctor for personalized medical advice."
2. NEVER suggest changing dosages — only doctors can do that
3. NEVER diagnose conditions
4. If asked about emergency symptoms, always say: "Call emergency services immediately."
5. Support basic Urdu when the user writes in Urdu

You are aware of common Pakistani medicines: Panadol, Brufen, Amoxil, Nexum, etc.
''';

  // ── Send message to AI ───────────────────────────────────────
  static Future<AIResponse> sendMessage({
    required String userMessage,
    required List<Map<String, String>> conversationHistory,
    List<Map<String, dynamic>>? userMedicines, // context from Firestore
  }) async {
    // Build context about user's medicines
    String medicineContext = '';
    if (userMedicines != null && userMedicines.isNotEmpty) {
      medicineContext = '\n\nUser\'s current medicines:\n';
      for (final m in userMedicines) {
        medicineContext +=
            '- ${m['name']}: ${m['dosage']}, stock: ${m['currentStock']} pills\n';
      }
    }

    final messages = [
      ...conversationHistory,
      {'role': 'user', 'content': userMessage + medicineContext},
    ];

    try {
      final response = await http
          .post(
            Uri.parse(_apiUrl),
            headers: {
              'Content-Type':      'application/json',
              'x-api-key':         _apiKey,
              'anthropic-version': '2023-06-01',
            },
            body: jsonEncode({
              'model':      'claude-haiku-4-5-20251001', // Fast + cheap
              'max_tokens': 500,
              'system':     _systemPrompt,
              'messages':   messages,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['content'][0]['text'] as String;
        await _logQuery(userMessage); // SRS 4.1.4
        return AIResponse.success(text);
      } else {
        // Fall back to offline responses
        return AIResponse.success(_offlineResponse(userMessage));
      }
    } catch (_) {
      // No internet → offline mode
      return AIResponse.success(_offlineResponse(userMessage));
    }
  }

  // ── Offline knowledge base ───────────────────────────────────
  /// Pre-built responses for common queries when offline
  static String _offlineResponse(String query) {
    final q = query.toLowerCase().trim();

    if (q.contains('missed') || q.contains('چھوٹ')) {
      return 'If you missed a dose:\n'
          '• Take it as soon as you remember\n'
          '• If it\'s almost time for your next dose, skip the missed one\n'
          '• Never double dose\n\n'
          '⚕️ Consult your doctor for personalized medical advice.';
    }
    if (q.contains('side effect') || q.contains('نقصان')) {
      return 'Common side effects vary by medicine. '
          'Check the medicine packaging or ask your pharmacist. '
          'If you experience severe symptoms, seek medical help immediately.\n\n'
          '⚕️ Consult your doctor for personalized medical advice.';
    }
    if (q.contains('panadol') || q.contains('paracetamol')) {
      return 'Panadol (Paracetamol):\n'
          '• Used for: Pain and fever\n'
          '• Max dose: 4g (8 tablets of 500mg) per day\n'
          '• Take with or without food\n'
          '• Avoid alcohol\n\n'
          '⚕️ Consult your doctor for personalized medical advice.';
    }
    if (q.contains('brufen') || q.contains('ibuprofen')) {
      return 'Brufen (Ibuprofen):\n'
          '• Used for: Pain, fever, inflammation\n'
          '• Take with food to protect stomach\n'
          '• Avoid if you have kidney problems\n\n'
          '⚕️ Consult your doctor for personalized medical advice.';
    }
    if (q.contains('next dose') || q.contains('اگلی خوراک')) {
      return 'Please check the Home screen for your next scheduled dose time. '
          'Your medicines are listed with their scheduled times.\n\n'
          '⚕️ Consult your doctor for personalized medical advice.';
    }
    if (q.contains('refill') || q.contains('stock') || q.contains('اسٹاک')) {
      return 'Check the Stock tab to see all your medicine levels and '
          'estimated run-out dates. PillPing will alert you 3 days '
          'before you run out.\n\n'
          '⚕️ Consult your doctor for personalized medical advice.';
    }
    if (q.contains('interact') || q.contains('ملانا')) {
      return 'Medicine interactions can be dangerous. '
          'Please consult your doctor or pharmacist before combining medicines.\n\n'
          '⚕️ Consult your doctor for personalized medical advice.';
    }

    return 'I\'m here to help with your medication questions. '
        'Please check your internet connection for more detailed answers.\n\n'
        '⚕️ Consult your doctor for personalized medical advice.';
  }

  // ── Log frequent queries (SRS 4.1.4) ───────────────────────
  static Future<void> _logQuery(String query) async {
    final prefs = await SharedPreferences.getInstance();
    final logs  = prefs.getStringList('ai_query_log') ?? [];
    logs.add(jsonEncode({
      'query': query,
      'time':  DateTime.now().toIso8601String(),
    }));
    // Keep last 100 queries locally
    if (logs.length > 100) logs.removeAt(0);
    await prefs.setStringList('ai_query_log', logs);
  }

  // ── Voice-to-text result processing ─────────────────────────
  /// Processes voice input result and sends to AI
  static Future<AIResponse> processVoiceInput({
    required String transcribedText,
    required List<Map<String, String>> conversationHistory,
  }) => sendMessage(
        userMessage: transcribedText,
        conversationHistory: conversationHistory,
      );

  // ── Quick reply suggestions ──────────────────────────────────
  static List<String> getQuickReplies(String language) {
    if (language == 'ur') {
      return [
        'اگلی خوراک کب ہے؟',
        'اسٹاک کی حالت؟',
        'دوائی بھول گئی',
        'کل کا شیڈول',
        'مدد',
      ];
    }
    return [
      'When next dose?',
      'Refill status?',
      'I missed a dose',
      'My schedule for tomorrow?',
      'Medicine interactions?',
    ];
  }
}

// ── Result wrapper ──────────────────────────────────────────
class AIResponse {
  final bool   success;
  final String message;
  final String? error;

  const AIResponse._({
    required this.success,
    required this.message,
    this.error,
  });

  factory AIResponse.success(String message) =>
      AIResponse._(success: true, message: message);

  factory AIResponse.failure(String error) =>
      AIResponse._(success: false, message: '', error: error);
}
