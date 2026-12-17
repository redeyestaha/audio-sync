import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class TranslationService {
  static const String _apiKeyKey = 'openai_api_key';
  static const String _apiUrl = 'https://api.openai.com/v1/chat/completions';
  static const String _model = 'gpt-4o-mini';

  /// Save API key to secure storage
  Future<void> saveApiKey(String apiKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiKeyKey, apiKey);
  }

  /// Load API key from storage
  Future<String?> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_apiKeyKey);
  }

  /// Check if API key is configured
  Future<bool> hasApiKey() async {
    final key = await getApiKey();
    return key != null && key.isNotEmpty;
  }

  /// Translate a single text
  Future<String> translateText(String text, {String? customApiKey}) async {
    final apiKey = customApiKey ?? await getApiKey();
    
    if (apiKey == null || apiKey.isEmpty) {
      return '[تنظیم API Key لازم است]';
    }

    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': _model,
          'messages': [
            {
              'role': 'system',
              'content': 'You are a translator. Translate the following English text to Persian (Farsi). Return only the translated text without any explanation.',
            },
            {
              'role': 'user',
              'content': text,
            },
          ],
          'temperature': 0.3,
          'max_tokens': 500,
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] as String;
      } else {
        return '[خطا در ترجمه: ${response.statusCode}]';
      }
    } catch (e) {
      return '[خطا: $e]';
    }
  }

  /// Batch translate multiple sentences
  Future<Map<int, String>> batchTranslate(
    List<String> sentences, {
    required Function(int, int) onProgress,
    String? customApiKey,
  }) async {
    final results = <int, String>{};
    
    for (int i = 0; i < sentences.length; i++) {
      onProgress(i + 1, sentences.length);
      
      final translated = await translateText(sentences[i], customApiKey: customApiKey);
      results[i] = translated;
      
      // Add small delay to respect rate limits
      await Future.delayed(const Duration(milliseconds: 500));
    }
    
    return results;
  }

  /// Test API key validity
  Future<bool> testApiKey(String apiKey) async {
    try {
      final response = await http.get(
        Uri.parse('https://api.openai.com/v1/models'),
        headers: {'Authorization': 'Bearer $apiKey'},
      ).timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
