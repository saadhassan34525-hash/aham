import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/openai_config.dart';

class AIChatService {
  static final AIChatService _instance = AIChatService._internal();
  factory AIChatService() => _instance;
  AIChatService._internal();

  static const String _prefsKey = 'openai_api_key_v1';

  Future<String?> _loadApiKey() async {
    if (OpenAIConfig.apiKey.isNotEmpty) return OpenAIConfig.apiKey;
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefsKey);
    return saved;
  }

  Future<void> saveApiKey(String apiKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, apiKey);
  }

  Future<String> getReply(String userMessage) async {
    final key = await _loadApiKey();
    if (key == null || key.isEmpty) {
      return 'AI is not configured yet. Please set your API key from the top-right menu.';
    }

    final uri = Uri.parse('${OpenAIConfig.baseUrl}/chat/completions');
    final body = json.encode({
      'model': OpenAIConfig.chatModel,
      'messages': [
        {'role': 'system', 'content': 'You are a helpful assistant for a special education app. Be concise and supportive.'},
        {'role': 'user', 'content': userMessage},
      ],
      'temperature': 0.4,
      'max_tokens': 256,
    });

    final response = await http.post(
      uri,
      headers: {
        'Authorization': 'Bearer $key',
        'Content-Type': 'application/json',
      },
      body: body,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = json.decode(response.body);
      final content = data['choices']?[0]?['message']?['content'];
      return (content is String && content.isNotEmpty)
          ? content.trim()
          : 'Sorry, I could not generate a response.';
    } else {
      return 'AI error: ${response.statusCode} ${response.reasonPhrase}';
    }
  }
} 