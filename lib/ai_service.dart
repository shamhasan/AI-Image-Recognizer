import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AiService {
  final String _baseUrl = 'https://openrouter.ai/api/v1/chat/completions';
  final String _apiKey = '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';

  Future<String> analyzeImage(File image) async {
    // Read image as bytes and encode to base64
    final bytes = await image.readAsBytes();
    final base64Image = base64Encode(bytes);
    final dataUrl = 'data:image/jpeg;base64,$base64Image';

    // Send image to OpenRouter
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      },
      body: jsonEncode({
        'model': 'google/gemma-3-4b-it:free', // or another multimodal model
        'messages': [
          {
            'role': 'user',
            'content': [
              {
                'type': 'text',
                'text': 'What is in this image? Please describe it detail in Indonesian language'
              },
              {
                'type': 'image_url',
                'image_url': {
                  'url': dataUrl
                }
              }
            ]
          }
        ]
      })
    );

    // Handle successful response
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'];
    }

    throw Exception("Failed to analyze image: ${response.statusCode} - ${response.body}");
  }
}
