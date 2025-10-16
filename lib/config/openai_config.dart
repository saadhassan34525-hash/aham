class OpenAIConfig {
  // Provide via --dart-define to avoid hardcoding secrets
  // Example: flutter run --dart-define=OPENAI_API_KEY=sk-... --dart-define=OPENAI_MODEL=gpt-3.5-turbo
  static const String apiKey = String.fromEnvironment('OPENAI_API_KEY', defaultValue: '');
  static const String baseUrl = 'https://api.openai.com/v1';
  static const String chatModel = String.fromEnvironment('OPENAI_MODEL', defaultValue: 'gpt-3.5-turbo');
} 