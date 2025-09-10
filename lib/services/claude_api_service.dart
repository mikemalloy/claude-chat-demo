import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ClaudeApiService {
  static const String baseUrl = 'http://localhost:3001/api/claude';
  static const String anthropicVersion = '2023-06-01';
  static const String defaultModel = 'claude-3-5-sonnet-20241022';
  
  String? _apiKey;
  String _model = defaultModel;
  int _maxTokens = 1000;
  double _temperature = 0.7;

  ClaudeApiService() {
    _apiKey = dotenv.env['CLAUDE_API_KEY'];
  }

  void setApiKey(String key) {
    _apiKey = key;
  }

  void setModel(String model) {
    _model = model;
  }

  void setMaxTokens(int tokens) {
    _maxTokens = tokens;
  }

  void setTemperature(double temp) {
    _temperature = temp.clamp(0.0, 1.0);
  }

  Future<String> sendMessage(String message, {List<Map<String, dynamic>>? conversationHistory}) async {
    if (_apiKey == null || _apiKey!.isEmpty || _apiKey == 'your_api_key_here') {
      throw Exception('API key not configured. Please set your Claude API key in settings.');
    }

    final messages = <Map<String, dynamic>>[];
    
    if (conversationHistory != null) {
      messages.addAll(conversationHistory);
    }
    
    messages.add({
      'role': 'user',
      'content': message,
    });

    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': _apiKey!,
        },
        body: jsonEncode({
          'model': _model,
          'max_tokens': _maxTokens,
          'temperature': _temperature,
          'messages': messages,
        }),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timed out. Please try again.');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['content'] != null && data['content'].isNotEmpty) {
          return data['content'][0]['text'] ?? 'No response received';
        }
        return 'No response received';
      } else if (response.statusCode == 401) {
        throw Exception('Invalid API key. Please check your API key in settings.');
      } else if (response.statusCode == 429) {
        throw Exception('Rate limit exceeded. Please wait a moment and try again.');
      } else if (response.statusCode == 400) {
        final error = jsonDecode(response.body);
        throw Exception('Bad request: ${error['error']?['message'] ?? 'Unknown error'}');
      } else {
        throw Exception('Failed to get response: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('SocketException')) {
        throw Exception('No internet connection. Please check your network.');
      }
      rethrow;
    }
  }

  Stream<String> sendMessageStream(String message, {List<Map<String, dynamic>>? conversationHistory}) async* {
    if (_apiKey == null || _apiKey!.isEmpty || _apiKey == 'your_api_key_here') {
      throw Exception('API key not configured. Please set your Claude API key in settings.');
    }

    final messages = <Map<String, dynamic>>[];
    
    if (conversationHistory != null) {
      messages.addAll(conversationHistory);
    }
    
    messages.add({
      'role': 'user',
      'content': message,
    });

    try {
      final request = http.Request('POST', Uri.parse(baseUrl));
      request.headers.addAll({
        'Content-Type': 'application/json',
        'x-api-key': _apiKey!,
      });
      
      request.body = jsonEncode({
        'model': _model,
        'max_tokens': _maxTokens,
        'temperature': _temperature,
        'messages': messages,
        'stream': true,
      });

      final response = await http.Client().send(request);
      
      if (response.statusCode != 200) {
        final body = await response.stream.bytesToString();
        if (response.statusCode == 401) {
          throw Exception('Invalid API key. Please check your API key in settings.');
        } else if (response.statusCode == 429) {
          throw Exception('Rate limit exceeded. Please wait a moment and try again.');
        } else {
          throw Exception('Failed to get response: ${response.statusCode} - $body');
        }
      }

      final stream = response.stream.transform(utf8.decoder).transform(const LineSplitter());
      
      await for (final line in stream) {
        if (line.startsWith('data: ')) {
          final data = line.substring(6);
          if (data == '[DONE]') break;
          
          try {
            final json = jsonDecode(data);
            if (json['type'] == 'content_block_delta' && 
                json['delta']?['type'] == 'text_delta') {
              yield json['delta']['text'];
            }
          } catch (e) {
            continue;
          }
        }
      }
    } catch (e) {
      if (e.toString().contains('SocketException')) {
        throw Exception('No internet connection. Please check your network.');
      }
      rethrow;
    }
  }
}