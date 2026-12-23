import 'package:flutter/material.dart';
import '../models/chat_model.dart';
import '../services/chat_service.dart';

class ChatController extends ChangeNotifier {
  final ChatService _chatService;

  ChatController([ChatService? chatService])
      : _chatService = chatService ?? ChatService();

  static const List<String> defaultSuggestions = [
    'Show top 10 products',
    'Which SKUs are low on stock?',
    'Summarize last 30 days returns',
  ];

  final List<ChatMessage> _messages = [
    ChatMessage(
      text:
          "Hello! I'm your Demand AI Assistant.\n\nAsk me about SKU stock status, 6-month sales performance, return rates, or demand forecasts.",
      isUser: false,
      timestamp: DateTime.now(),
      suggestions: defaultSuggestions,
    ),
  ];

  bool _isTyping = false;

  List<ChatMessage> get messages => _messages;
  bool get isTyping => _isTyping;

  Future<void> sendMessage(String text, {String contextInfo = ''}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isTyping) return;

    _messages.add(
      ChatMessage(
        text: trimmed,
        isUser: true,
        timestamp: DateTime.now(),
      ),
    );
    _isTyping = true;
    notifyListeners();

    try {
      final history = _messages
          .where((m) => m.stockCard == null && !m.isError)
          .map(
            (m) => {
              'role': m.isUser ? 'user' : 'assistant',
              'content': m.text,
            },
          )
          .toList();

      final reply = await _chatService.askChatbot(
        question: trimmed,
        context: contextInfo,
        history: history,
      );

      _messages.add(
        ChatMessage(
          text: reply.answer.isNotEmpty
              ? reply.answer
              : 'Here is what I found for "$trimmed":',
          isUser: false,
          timestamp: DateTime.now(),
          stockCard: reply.stockCard,
          kpis: reply.kpis,
          chart: reply.chart,
          table: reply.table,
          suggestions: reply.suggestions,
          isError: reply.isError,
          retryQuestion: reply.isError ? trimmed : null,
        ),
      );
    } catch (_) {
      _messages.add(
        ChatMessage(
          text:
              "I'm sorry, I encountered an issue. Please check your internet connection.",
          isUser: false,
          timestamp: DateTime.now(),
          isError: true,
          retryQuestion: trimmed,
        ),
      );
    } finally {
      _isTyping = false;
      notifyListeners();
    }
  }

  void clearChat() {
    _messages.clear();
    _messages.add(
      ChatMessage(
        text: 'Chat history cleared. How can I assist you with Demand AI today?',
        isUser: false,
        timestamp: DateTime.now(),
        suggestions: defaultSuggestions,
      ),
    );
    notifyListeners();
  }
}
