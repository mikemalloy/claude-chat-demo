import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/message.dart';
import '../services/claude_api_service.dart';

class ChatProvider extends ChangeNotifier {
  final ClaudeApiService _apiService = ClaudeApiService();
  final List<Message> _messages = [];
  bool _isLoading = false;
  String? _error;
  final String _storageKey = 'chat_history';
  
  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  ChatProvider() {
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final messagesJson = prefs.getStringList(_storageKey);
      
      if (messagesJson != null) {
        _messages.clear();
        for (final json in messagesJson) {
          _messages.add(Message.fromJson(json));
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading messages: $e');
    }
  }

  Future<void> _saveMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final messagesJson = _messages.map((m) => m.toJson()).toList();
      await prefs.setStringList(_storageKey, messagesJson);
    } catch (e) {
      debugPrint('Error saving messages: $e');
    }
  }

  List<Map<String, dynamic>> _getConversationHistory() {
    final history = <Map<String, dynamic>>[];
    
    for (final message in _messages) {
      history.add({
        'role': message.isUser ? 'user' : 'assistant',
        'content': message.content,
      });
    }
    
    return history.length > 20 
        ? history.sublist(history.length - 20) 
        : history;
  }

  Future<void> sendMessage(String content) async {
    if (content.trim().isEmpty) return;
    
    _error = null;
    
    final userMessage = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content.trim(),
      isUser: true,
      timestamp: DateTime.now(),
    );
    
    _messages.add(userMessage);
    _isLoading = true;
    notifyListeners();
    
    try {
      final conversationHistory = _getConversationHistory();
      conversationHistory.removeLast();
      
      final response = await _apiService.sendMessage(
        content.trim(),
        conversationHistory: conversationHistory,
      );
      
      final assistantMessage = Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: response,
        isUser: false,
        timestamp: DateTime.now(),
      );
      
      _messages.add(assistantMessage);
      await _saveMessages();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      
      final errorMessage = Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: 'Error: $_error',
        isUser: false,
        timestamp: DateTime.now(),
      );
      _messages.add(errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Stream<String> sendMessageStream(String content) async* {
    if (content.trim().isEmpty) return;
    
    _error = null;
    
    final userMessage = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content.trim(),
      isUser: true,
      timestamp: DateTime.now(),
    );
    
    _messages.add(userMessage);
    _isLoading = true;
    notifyListeners();
    
    String fullResponse = '';
    Message? assistantMessage;
    
    try {
      final conversationHistory = _getConversationHistory();
      conversationHistory.removeLast();
      
      final responseStream = _apiService.sendMessageStream(
        content.trim(),
        conversationHistory: conversationHistory,
      );
      
      await for (final chunk in responseStream) {
        fullResponse += chunk;
        
        if (assistantMessage == null) {
          assistantMessage = Message(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            content: fullResponse,
            isUser: false,
            timestamp: DateTime.now(),
          );
          _messages.add(assistantMessage);
        } else {
          final index = _messages.indexOf(assistantMessage);
          if (index != -1) {
            _messages[index] = assistantMessage.copyWith(content: fullResponse);
          }
        }
        
        notifyListeners();
        yield chunk;
      }
      
      await _saveMessages();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      
      if (assistantMessage != null) {
        final index = _messages.indexOf(assistantMessage);
        if (index != -1) {
          _messages.removeAt(index);
        }
      }
      
      final errorMessage = Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: 'Error: $_error',
        isUser: false,
        timestamp: DateTime.now(),
      );
      _messages.add(errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retryLastMessage() async {
    if (_messages.isEmpty) return;
    
    Message? lastUserMessage;
    for (int i = _messages.length - 1; i >= 0; i--) {
      if (_messages[i].isUser) {
        lastUserMessage = _messages[i];
        break;
      }
    }
    
    if (lastUserMessage == null) return;
    
    for (int i = _messages.length - 1; i >= 0; i--) {
      if (!_messages[i].isUser && 
          _messages[i].timestamp.isAfter(lastUserMessage.timestamp)) {
        _messages.removeAt(i);
      }
    }
    
    notifyListeners();
    await sendMessage(lastUserMessage.content);
  }

  void clearChat() {
    _messages.clear();
    _error = null;
    _saveMessages();
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void setApiKey(String key) {
    _apiService.setApiKey(key);
  }

  void setModel(String model) {
    _apiService.setModel(model);
  }

  void setMaxTokens(int tokens) {
    _apiService.setMaxTokens(tokens);
  }

  void setTemperature(double temperature) {
    _apiService.setTemperature(temperature);
  }
}