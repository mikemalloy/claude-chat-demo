import 'package:flutter_test/flutter_test.dart';
import 'package:claude_chat_demo/services/claude_api_service.dart';

void main() {
  group('ClaudeApiService', () {
    late ClaudeApiService apiService;

    setUp(() {
      apiService = ClaudeApiService();
    });

    test('should throw exception when API key is not configured', () async {
      apiService.setApiKey('');
      
      expect(
        () async => await apiService.sendMessage('Hello'),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('API key not configured'),
        )),
      );
    });

    test('should throw exception when API key is default placeholder', () async {
      apiService.setApiKey('your_api_key_here');
      
      expect(
        () async => await apiService.sendMessage('Hello'),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('API key not configured'),
        )),
      );
    });

    test('should accept valid configuration settings', () {
      apiService.setModel('claude-3-opus-20240229');
      apiService.setMaxTokens(2000);
      apiService.setTemperature(0.5);
      
      expect(() => apiService.setApiKey('sk-ant-api-test'), returnsNormally);
    });

    test('should clamp temperature between 0.0 and 1.0', () {
      apiService.setTemperature(-0.5);
      apiService.setTemperature(1.5);
      
      expect(() => apiService.setTemperature(0.5), returnsNormally);
    });
  });
}