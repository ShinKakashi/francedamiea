// C:/mark/DarkSystem-main/chat_ui/lib/services/gemini_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';

class GeminiService {
  static const String apiKey = 'AIzaSyDNqJV7LOyyqDBZ0vmA5Acbx90tcdApUWQ';

  // USE THE EXACT MODEL NAMES FROM YOUR DASHBOARD
  // Available models (lowercase with dashes):
  static const String _modelName = 'gemini-2.5-flash-lite'; // From your dashboard
  // Alternative: 'gemini-3-flash' if 2.5 doesn't work

  static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1beta/models/';

  static List<Map<String, dynamic>> _formatMessages(List<ChatMessage> messages) {
    if (messages.isEmpty) return [];
    final List<Map<String, dynamic>> formattedMessages = [];
    for (var message in messages) {
      formattedMessages.add({
        'role': message.role == 'user' ? 'user' : 'model',
        'parts': [{'text': message.text}],
      });
    }
    return formattedMessages;
  }

  static Future<String> sendMultiTurnMessage(
      List<ChatMessage> conversationHistory,
      String newUserMessage,
      {String? topic, String language = 'English'}
      ) async {
    try {
      final formalLang = language[0].toUpperCase() + language.substring(1);

      // Prepare all messages
      final List<Map<String, dynamic>> contents = [];

      // System instruction
      String systemInstruction = 'You MUST answer ALL questions in $formalLang language only. This is mandatory.';

      if (topic != null) {
        systemInstruction += ' You are an expert on $topic. Only answer questions about $topic. For unrelated questions, say: "I can only discuss $topic topics."';
      }

      // Format the conversation properly
      if (conversationHistory.isNotEmpty) {
        contents.addAll(_formatMessages(conversationHistory));
      }

      // Add system instruction and new message
      final fullPrompt = '$systemInstruction\n\nUser question: $newUserMessage';

      contents.add({
        'role': 'user',
        'parts': [{'text': fullPrompt}]
      });

      print('📤 Using model: $_modelName');
      print('📝 Full URL: ${_baseUrl}$_modelName:generateContent?key=API_KEY_HIDDEN');

      final response = await http.post(
        Uri.parse('${_baseUrl}$_modelName:generateContent?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': contents,
          'generationConfig': {
            'temperature': 0.7,
            'maxOutputTokens': 1024,
          }
        }),
      );

      print('📥 Status: ${response.statusCode}');
      if (response.statusCode != 200) {
        print('📥 Error body: ${response.body}');
      }

      return _handleApiResponse(response);
    } catch (e) {
      print('❌ Exception: $e');
      return 'Error: ${e.toString()}';
    }
  }

  static Future<String> sendMultiModalMessage(
      String text,
      File image,
      {String? topic, String language = 'English'}
      ) async {
    try {
      // For Gemini 2.5 Flash Lite - check if it supports images
      // If not, we might need to use a different model for images
      final modelToUse = _modelName;

      final formalLang = language[0].toUpperCase() + language.substring(1);
      final imageBytes = await image.readAsBytes();
      final String base64Image = base64Encode(imageBytes);

      String systemInstruction = 'Analyze this image. Answer in $formalLang only.';
      if (topic != null) {
        systemInstruction += ' Focus on $topic aspects.';
      }

      String promptText = text.isEmpty ? "Describe what you see." : text;

      final contents = [
        {
          'parts': [
            {'text': '$systemInstruction\n\n$promptText'},
            {
              'inline_data': {
                'mime_type': 'image/jpeg',
                'data': base64Image,
              }
            }
          ]
        }
      ];

      print('🖼️ Using model for image: $modelToUse');

      final response = await http.post(
        Uri.parse('${_baseUrl}$modelToUse:generateContent?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': contents,
          'generationConfig': {
            'temperature': 0.4,
            'maxOutputTokens': 1024,
          }
        }),
      );

      print('📥 Image response status: ${response.statusCode}');
      if (response.statusCode != 200) {
        print('📥 Image error: ${response.body}');

        // If this model doesn't support images, try gemini-3-flash
        if (response.body.contains('not support') || response.statusCode == 400) {
          return 'Note: $modelToUse may not support image analysis. Please try text questions.';
        }
      }

      return _handleApiResponse(response);
    } catch (e) {
      return 'Error: $e';
    }
  }

  static String _handleApiResponse(http.Response response) {
    if (response.statusCode == 200) {
      try {
        final data = jsonDecode(response.body);

        if (data['candidates'] != null &&
            data['candidates'].isNotEmpty &&
            data['candidates'][0]['content']?['parts'] != null &&
            data['candidates'][0]['content']['parts'].isNotEmpty) {

          final text = data['candidates'][0]['content']['parts'][0]['text'];
          print('✅ Response received (${text.length} chars)');
          return text;
        }
        return 'No response from AI.';
      } catch (e) {
        print('❌ JSON parse error: $e');
        return 'Error parsing response: $e';
      }
    } else {
      try {
        final errorData = jsonDecode(response.body);
        final errorMessage = errorData['error']?['message'] ?? response.body;

        print('❌ API Error: $errorMessage');

        // Try alternative models if this one fails
        if (response.statusCode == 404) {
          return 'Model $_modelName not found. Try using gemini-3-flash instead.';
        }

        return 'API Error (${response.statusCode}): $errorMessage';
      } catch (e) {
        return 'API Error (${response.statusCode}): ${response.body}';
      }
    }
  }

  // TEST SPECIFIC MODELS FROM YOUR DASHBOARD
  static Future<void> testAvailableModels() async {
    print('🧪 TESTING MODELS FROM YOUR DASHBOARD...');

    // Models shown in your dashboard
    final testModels = [
      'gemini-2.5-flash-lite',    // Primary - from your dashboard
      'gemini-3-flash',           // Alternative - from your dashboard
      'gemini-2.5-flash',         // Another possible format
      'gemini-2.5-flash-tts',     // For TTS if needed
    ];

    for (var model in testModels) {
      print('\n🔍 Testing: $model');

      try {
        final url = 'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey';
        print('🔗 URL: ${url.replaceAll(apiKey, 'API_KEY_HIDDEN')}');

        final response = await http.post(
          Uri.parse(url),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'contents': [{
              'parts': [{'text': 'Say "TEST SUCCESS" if this model works.'}]
            }],
            'generationConfig': {
              'temperature': 0.1,
              'maxOutputTokens': 20,
            }
          }),
        );

        if (response.statusCode == 200) {
          print('✅ $model WORKS!');
          try {
            final data = jsonDecode(response.body);
            final text = data['candidates'][0]['content']['parts'][0]['text'];
            print('   Response: "$text"');
          } catch (e) {
            print('   Response: ${response.body}');
          }
        } else {
          print('❌ $model FAILED: ${response.statusCode}');
          if (response.body.length < 200) {
            print('   Error: ${response.body}');
          }
        }
      } catch (e) {
        print('❌ $model ERROR: $e');
      }
    }
  }

  // Function to manually test which API version works
  static Future<void> testApiVersions() async {
    print('🔧 TESTING DIFFERENT API VERSIONS...');

    final versions = ['v1beta', 'v1', 'v1alpha'];
    final model = 'gemini-2.5-flash-lite';

    for (var version in versions) {
      print('\n🔍 Testing API version: $version');

      try {
        final url = 'https://generativelanguage.googleapis.com/$version/models/$model:generateContent?key=$apiKey';

        final response = await http.post(
          Uri.parse(url),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'contents': [{
              'parts': [{'text': 'Hello'}]
            }]
          }),
        );

        print('   Status: ${response.statusCode}');
        if (response.statusCode == 200) {
          print('   ✅ Version $version works!');
          break;
        }
      } catch (e) {
        print('   ❌ Error: $e');
      }
    }
  }
}