import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');

  late final GenerativeModel model = GenerativeModel(
    model: 'gemini-1.5-pro',
    apiKey: _apiKey,
  );

  void _ensureApiKey() {
    if (_apiKey.trim().isEmpty) {
      throw StateError(
          'GEMINI_API_KEY manquante. Lance l’app avec --dart-define=GEMINI_API_KEY=...');
    }
  }

  Future<String> askGemini(String message) async {
    _ensureApiKey();
    final content = [Content.text(message)];
    final response = await model.generateContent(content);
    return response.text ?? "Pas de réponse";
  }

  Stream<String> sendMessageStream(String message) async* {
    _ensureApiKey();
    final content = [Content.text(message)];
    final response = model.generateContentStream(content);

    await for (final chunk in response) {
      final text = chunk.text;
      if (text != null && text.isNotEmpty) {
        yield text;
      }
    }
  }
}
