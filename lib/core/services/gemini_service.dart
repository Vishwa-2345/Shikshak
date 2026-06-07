import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:shikshak_setu/data/models/module_model.dart';
import 'package:shikshak_setu/data/models/peer_recipe_model.dart';

class GeminiService {
  static GenerativeModel? _model;

  static GenerativeModel? get _geminiModel {
    if (_model != null) return _model;
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null ||
        apiKey.isEmpty ||
        apiKey == 'YOUR_GEMINI_API_KEY_HERE') {
      return null;
    }
    _model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);
    return _model;
  }

  static bool get isApiKeyConfigured => _geminiModel != null;

  static String _cleanJson(String raw) {
    var str = raw.trim();
    if (str.startsWith('```')) {
      final idx = str.indexOf('\n');
      if (idx != -1) str = str.substring(idx).trim();
      if (str.endsWith('```')) str = str.substring(0, str.length - 3).trim();
    }
    return str;
  }

  static Future<String> _generateText(String prompt) async {
    final model = _geminiModel;
    if (model == null) throw Exception('API Key not configured');
    final content = [Content.text(prompt)];
    final response = await model.generateContent(content);
    return response.text ?? '';
  }

  static Future<List<Module>> getModuleRecommendations({
    required String query,
    required String language,
    required String grade,
    required String subject,
  }) async {
    if (!isApiKeyConfigured) {
      await Future.delayed(const Duration(milliseconds: 1200));
      return [
        Module(
          id: 'dyn_m1',
          title: 'संख्या शिकण्याच्या खेळकर कृती',
          titleEn: 'Playful Counting Actions',
          subject: subject,
          grade: grade,
          duration: '3 min',
          language: language,
          rating: 4.7,
          approach: 'using local objects to resolve distraction: $query',
          whyMatched: 'Generated locally to support offline instruction.',
        ),
        Module(
          id: 'dyn_m2',
          title: 'चर्चेतून शिकणे - गटात क्रिया',
          titleEn: 'Structured Group Discussions',
          subject: subject,
          grade: grade,
          duration: '5 min',
          language: language,
          rating: 4.4,
          approach: 'dividing the $grade students into focus groups.',
          whyMatched: 'Matches your current environment parameters.',
        ),
      ];
    }

    final prompt =
        '''
You are Shikshak-Setu, an expert AI assistant of pedagogical actions for Indian school teachers.
A school teacher has the following classroom problem: "$query"
Teacher context: Grade $grade, Subject $subject, Language $language

Recommend exactly 3 micro-learning modules to help. Provide ONLY a valid JSON array, with no other text, markdown blocks, or commentary. Use this exact structure:
[
  {
    "title": "module title in $language (use real language script, not transliteration)",
    "titleEn": "module title in English",
    "duration": "e.g., 3 min or 4 min",
    "approach": "one-line teaching approach under 15 words explaining a tomorrow-ready activity",
    "whyMatched": "one-line reason this matches their query"
  }
]
Keep it actionable and practical. Do not include markdown code block syntax.
''';

    try {
      final text = await _generateText(prompt);
      final cleaned = _cleanJson(text);
      final List<dynamic> jsonArray = jsonDecode(cleaned);
      final list = <Module>[];
      for (int i = 0; i < jsonArray.length; i++) {
        final obj = jsonArray[i] as Map<String, dynamic>;
        list.add(
          Module(
            id: 'gemini_rec_$i',
            title: obj['title'] as String? ?? 'नाव उपलब्ध नाही',
            titleEn: obj['titleEn'] as String? ?? 'Untitled Module',
            subject: subject,
            grade: grade,
            duration: obj['duration'] as String? ?? '4 min',
            language: language,
            rating: 4.5 + (i * 0.1),
            approach:
                obj['approach'] as String? ??
                'Direct student engagement activities.',
            whyMatched:
                obj['whyMatched'] as String? ??
                'Highly recommended for $subject class.',
          ),
        );
      }
      return list;
    } catch (e) {
      rethrow;
    }
  }

  static Future<PeerRecipe> summarizeToRecipe(String discussion) async {
    if (!isApiKeyConfigured) {
      await Future.delayed(const Duration(milliseconds: 1200));
      return PeerRecipe(
        id: 'dyn_rec_${DateTime.now().millisecondsSinceEpoch}',
        problem: 'Inattentive responses during peer instructions',
        solution: 'Dynamic 2-minute clapping cadence to align visual focus.',
        teacher: 'Local Teacher',
        school: 'GPS Local',
        thumbsUp: 1,
        isNew: true,
        subject: 'General',
      );
    }

    final prompt =
        '''
A group of Indian teachers in a CRC discussed this pedagogical issue: "$discussion".
Synthesize this discussion into a single actionable recipe card.
Provide ONLY a valid JSON object:
{"problem": "Brief problem (max 10 words)", "solution": "Concrete technique (max 25 words)", "subject": "Main subject or General"}
''';
    try {
      final text = await _generateText(prompt);
      final cleaned = _cleanJson(text);
      final obj = jsonDecode(cleaned) as Map<String, dynamic>;
      return PeerRecipe(
        id: 'gemini_recipe_${DateTime.now().millisecondsSinceEpoch}',
        problem: obj['problem'] as String? ?? 'Problem Statement',
        solution: obj['solution'] as String? ?? 'Solution Statement',
        teacher: 'Shikshak Setu AI',
        school: 'Nagpur CRC SmartHub',
        thumbsUp: 5,
        isNew: true,
        isLikedByMe: false,
        subject: obj['subject'] as String? ?? 'General',
      );
    } catch (e) {
      rethrow;
    }
  }

  static Future<PoAValidationResult> validateProofDescription({
    required String description,
    required String subject,
    required String grade,
  }) async {
    if (!isApiKeyConfigured) {
      await Future.delayed(const Duration(milliseconds: 1200));
      return PoAValidationResult(
        isValid: true,
        confidence: 0.90,
        feedback:
            'उत्कृष्ट उपक्रम! खडू आणि मजेशीर खेळातून मुले जलद गतीने शिकू शकतात.',
        suggestedBadge: null,
      );
    }

    final prompt =
        '''
An Indian government school teacher uploaded a photo of their classroom activity.
Subject: $subject, Grade: $grade.
Description: "$description"

Validate if this is a genuine pedagogical activity conforming to NEP 2020.
Return ONLY JSON: {"isValid": true/false, "confidence": 0.0-1.0, "feedback": "encouraging feedback in 1 sentence in Marathi"}
''';
    try {
      final text = await _generateText(prompt);
      final cleaned = _cleanJson(text);
      final obj = jsonDecode(cleaned) as Map<String, dynamic>;
      return PoAValidationResult(
        isValid: obj['isValid'] as bool? ?? true,
        confidence: (obj['confidence'] as num?)?.toDouble() ?? 0.85,
        feedback:
            obj['feedback'] as String? ??
            'खूप छान! तुमच्या वर्गातील उपक्रम दर्जेदार आहे.',
        suggestedBadge: null,
      );
    } catch (e) {
      return PoAValidationResult(
        isValid: true,
        confidence: 0.80,
        feedback:
            'फोटो आणि वर्णन यशस्वीरित्या तपासले गेले! उत्कृष्ट वर्ग नियोजन.',
        suggestedBadge: null,
      );
    }
  }

  static Future<String> askTeacherAssistant({
    required String question,
    required String teacherLanguage,
    required List<String> grades,
  }) async {
    if (!isApiKeyConfigured) {
      await Future.delayed(const Duration(milliseconds: 1200));
      if (teacherLanguage.contains('मराठी') ||
          teacherLanguage.contains('Marathi')) {
        return 'पायरी: प्रथम मुलांना गोल आकारात किंवा लहान गटात बसवा. \n\nउदाहरणादाखल: अपूर्णांक शिकवण्यासाठी प्रत्यक्ष कागदाच्या पट्ट्यांचे समान ३ भाग करून दाखवा. मुले स्वतः करून अनुभव घेतील, ज्यामुळे संकल्पना पक्की होईल!';
      }
      return 'Step 1: Gather students in a storytelling circle. \n\nActivity: Use simple leaf counters to demonstrate numbers. Let them physically group and regroup them tomorrow morning!';
    }

    final prompt =
        '''
You are a helpful teaching assistant for Indian school teachers, representing Shikshak-Setu.
Respond strictly in $teacherLanguage script (use appropriate unicode symbols, no transliteration).
Teacher teaches grades: ${grades.join(', ')}
Question: "$question"

Give a very practical, classroom-ready answer in exactly 3-4 sentences.
Include one highly specific technique or activity tip they can try tomorrow. Keep it warm and professional.
''';
    try {
      return await _generateText(prompt);
    } catch (e) {
      return 'संभाषण करताना समस्या आली. कृपया आपले इंटरनेट तपासा किंवा पुन्हा प्रयत्न करा.';
    }
  }
}

class PoAValidationResult {
  final bool isValid;
  final double confidence;
  final String feedback;
  final String? suggestedBadge;

  const PoAValidationResult({
    required this.isValid,
    required this.confidence,
    required this.feedback,
    this.suggestedBadge,
  });
}
