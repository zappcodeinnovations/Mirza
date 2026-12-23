import 'dart:convert';
import '../core/api_client.dart';
import '../core/api_endpoints.dart';
import '../models/chat_model.dart';

class ChatService {
  final ApiClient _apiClient;

  ChatService([ApiClient? apiClient]) : _apiClient = apiClient ?? ApiClient();

  Future<ChatApiResponse> askChatbot({
    required String question,
    String context = '',
    List<Map<String, dynamic>> history = const [],
  }) async {
    try {
      final body = {
        'question': question,
        'context': context,
        'history': history,
      };

      final response = await _apiClient.post(
        ApiEndpoints.chatbot,
        body: body,
        requireAuth: true,
      );

      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);
          if (data is Map<String, dynamic>) {
            return ChatApiResponse.fromJson(data);
          }
          return ChatApiResponse(
            success: true,
            answer: response.body,
            stockCard: StockCardData.parse(response.body),
          );
        } catch (_) {
          return ChatApiResponse(
            success: true,
            answer: response.body,
            stockCard: StockCardData.parse(response.body),
          );
        }
      }

      return ChatApiResponse(
        success: false,
        answer: 'Unable to reach assistant (Error ${response.statusCode}).',
        isError: true,
      );
    } catch (e) {
      return ChatApiResponse(
        success: false,
        answer: 'Network connection issue: $e',
        isError: true,
      );
    }
  }
}
