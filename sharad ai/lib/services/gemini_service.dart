import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../core/constants/app_constants.dart';
import '../models/chat_message.dart';

class GeminiImageEditResult {
  final Uint8List? imageBytes;
  final String text;

  const GeminiImageEditResult({this.imageBytes, required this.text});
}

class GeminiException implements Exception {
  final String message;
  const GeminiException(this.message);

  @override
  String toString() => message;
}

class GeminiService {
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  Future<String> sendChatMessage({
    required String apiKey,
    required String model,
    required ReplyLengthMode replyMode,
    required List<ChatMessage> history,
    required String prompt,
    String? imagePath,
    String? audioPath,
  }) async {
    final cleanKey = apiKey.trim();
    if (cleanKey.isEmpty) {
      throw const GeminiException(
        'Gemini API Key नहीं मिली। कृपया Settings में जाकर अपनी Gemini API Key दर्ज करें।',
      );
    }

    final contents = <Map<String, dynamic>>[];

    // Include recent conversation turns for context (up to last 14 turns)
    final recent = history.length > 14
        ? history.sublist(history.length - 14)
        : history;

    for (final msg in recent) {
      if (msg.isError || msg.text.trim().isEmpty) continue;
      contents.add({
        'role': msg.role == MessageRole.user ? 'user' : 'model',
        'parts': [
          {'text': msg.text},
        ],
      });
    }

    final currentParts = <Map<String, dynamic>>[];

    if (imagePath != null && imagePath.isNotEmpty) {
      final file = File(imagePath);
      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        final lower = imagePath.toLowerCase();
        final mime = lower.endsWith('.png') ? 'image/png' : 'image/jpeg';
        currentParts.add({
          'inlineData': {
            'mimeType': mime,
            'data': base64Encode(bytes),
          },
        });
      }
    }

    if (audioPath != null && audioPath.isNotEmpty) {
      final file = File(audioPath);
      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        final lower = audioPath.toLowerCase();
        final mime = lower.endsWith('.wav')
            ? 'audio/wav'
            : (lower.endsWith('.mp3') ? 'audio/mp3' : 'audio/mp4');
        currentParts.add({
          'inlineData': {
            'mimeType': mime,
            'data': base64Encode(bytes),
          },
        });
      }
    }

    final effectivePrompt = prompt.trim().isNotEmpty
        ? prompt.trim()
        : (audioPath != null
            ? 'Please listen to this voice note carefully and respond warmly in the same language (Hindi/English/Hinglish).'
            : 'Please analyze this image and explain clearly.');

    currentParts.add({'text': effectivePrompt});
    contents.add({'role': 'user', 'parts': currentParts});

    final body = {
      'systemInstruction': {
        'parts': [
          {'text': AppConstants.buildSystemPrompt(replyMode)},
        ],
      },
      'contents': contents,
      'generationConfig': {
        'temperature': 0.75,
        'topP': 0.95,
        'maxOutputTokens': 2048,
      },
    };

    final uri = Uri.parse('$_baseUrl/$model:generateContent?key=$cleanKey');
    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 60));

    final decoded = _safeJsonDecode(response.body);
    if (response.statusCode != 200) {
      final errMsg = decoded?['error']?['message'] as String? ??
          'Gemini API error (${response.statusCode})';
      throw GeminiException(errMsg);
    }

    final text = _extractText(decoded);
    if (text.isEmpty) {
      throw const GeminiException('Gemini से कोई उत्तर प्राप्त नहीं हुआ। कृपया पुनः प्रयास करें।');
    }
    return text;
  }

  Future<GeminiImageEditResult> editImage({
    required String apiKey,
    required String model,
    required Uint8List imageBytes,
    required String editInstruction,
  }) async {
    final cleanKey = apiKey.trim();
    if (cleanKey.isEmpty) {
      throw const GeminiException(
        'AI Image Edit के लिए Settings में अपनी Gemini API Key जोड़ें। (Manual filters/stickers बिना key के भी काम करते हैं!)',
      );
    }

    final uri = Uri.parse('$_baseUrl/$model:generateContent?key=$cleanKey');
    final body = {
      'contents': [
        {
          'role': 'user',
          'parts': [
            {
              'inlineData': {
                'mimeType': 'image/png',
                'data': base64Encode(imageBytes),
              },
            },
            {
              'text':
                  'Edit this image carefully following this instruction while keeping faces and important details natural and respectful: $editInstruction',
            },
          ],
        },
      ],
      'generationConfig': {
        'responseModalities': ['TEXT', 'IMAGE'],
      },
    };

    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 90));

    final decoded = _safeJsonDecode(response.body);
    if (response.statusCode != 200) {
      final errMsg = decoded?['error']?['message'] as String? ??
          'Gemini Image Edit error (${response.statusCode})';
      throw GeminiException(errMsg);
    }

    final candidates = decoded?['candidates'] as List<dynamic>? ?? [];
    if (candidates.isEmpty) {
      throw const GeminiException('AI Image Edit से कोई परिणाम नहीं मिला।');
    }

    final parts =
        (candidates.first as Map<String, dynamic>)['content']?['parts']
            as List<dynamic>? ??
            [];

    Uint8List? outBytes;
    final textBuffer = StringBuffer();

    for (final part in parts) {
      final map = part as Map<String, dynamic>;
      if (map['text'] is String) {
        textBuffer.writeln(map['text']);
      }
      final inline = map['inlineData'] as Map<String, dynamic>?;
      if (inline != null && inline['data'] is String) {
        outBytes = base64Decode(inline['data'] as String);
      }
    }

    return GeminiImageEditResult(
      imageBytes: outBytes,
      text: textBuffer.toString().trim(),
    );
  }

  Future<bool> testConnection({
    required String apiKey,
    required String model,
  }) async {
    final reply = await sendChatMessage(
      apiKey: apiKey,
      model: model,
      replyMode: ReplyLengthMode.concise,
      history: const [],
      prompt: 'Namaste! Say Pranam to Pandit Rakesh Sharma (Lala Mama) in one warm line.',
    );
    return reply.isNotEmpty;
  }

  Future<List<String>> fetchAvailableModels(String apiKey) async {
    final cleanKey = apiKey.trim();
    if (cleanKey.isEmpty) return const [];

    final uri = Uri.parse('$_baseUrl?key=$cleanKey&pageSize=100');
    final response = await http.get(uri).timeout(const Duration(seconds: 25));
    if (response.statusCode != 200) return const [];

    final decoded = _safeJsonDecode(response.body);
    final models = decoded?['models'] as List<dynamic>? ?? [];
    final out = <String>[];
    for (final m in models) {
      final map = m as Map<String, dynamic>;
      final name = (map['name'] as String? ?? '').replaceFirst('models/', '');
      final methods = (map['supportedGenerationMethods'] as List<dynamic>? ?? [])
          .cast<String>();
      if (name.isNotEmpty &&
          methods.contains('generateContent') &&
          name.contains('gemini')) {
        out.add(name);
      }
    }
    return out;
  }

  Map<String, dynamic>? _safeJsonDecode(String raw) {
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  String _extractText(Map<String, dynamic>? decoded) {
    final candidates = decoded?['candidates'] as List<dynamic>? ?? [];
    if (candidates.isEmpty) return '';
    final content =
        (candidates.first as Map<String, dynamic>)['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>? ?? [];
    return parts
        .map((p) => (p as Map<String, dynamic>)['text'])
        .whereType<String>()
        .join('\n')
        .trim();
  }
}
