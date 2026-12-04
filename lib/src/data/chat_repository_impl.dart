// dart, flutter, http implementation of ChatRepository, lib/src/data/chat_repository_impl.dart
import 'package:dio/dio.dart';
import '../domain/chat_repository.dart';
import '../domain/entities.dart';

const String baseUrl = 'http://10.7.240.193:8000';

class ChatRepositoryImpl implements ChatRepository {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
  ));

  @override
  Future<ChatReply> sendMessage(String message, {String? conversationId, String? role}) async {
    try {
      final resp = await _dio.post('/api/chat', data: {
        'message': message,
        'conversationId': conversationId,
        'role': role,
      });
      return ChatReply(reply: resp.data['reply'], conversationId: resp.data['conversationId']);
    } on DioException catch (e) {
      throw ApiException(_extractError(e));
    }
  }

  @override
  Future<ChatReply> sendImageMessage(
    String imagePath, {
    required String message,
    String? conversationId,
    String? role,
  }) async {
    try {
      final form = FormData.fromMap({
        'message': message,
        'conversationId': conversationId,
        'role': role,
        'image': await MultipartFile.fromFile(imagePath),
      });
      final resp = await _dio.post('/api/chat/image', data: form);
      return ChatReply(reply: resp.data['reply'], conversationId: resp.data['conversationId']);
    } on DioException catch (e) {
      throw ApiException(_extractError(e));
    }
  }

  @override
  Future<List<ConversationSummary>> getConversations() async {
    try {
      final resp = await _dio.get('/api/conversations');
      return (resp.data as List)
          .map((e) => ConversationSummary(
                id: e['id'],
                title: e['title'],
                createdAt: DateTime.parse(e['created_at']),
              ))
          .toList();
    } on DioException catch (e) {
      throw ApiException(_extractError(e));
    }
  }

  @override
  Future<List<ChatMessage>> getConversation(String id) async {
    try {
      final resp = await _dio.get('/api/conversations/$id');
      final messages = resp.data['messages'] as List;
      return messages
          .map((e) => ChatMessage(
                role: e['role'],
                content: e['content'],
                createdAt: DateTime.parse(e['created_at']),
              ))
          .toList();
    } on DioException catch (e) {
      throw ApiException(_extractError(e));
    }
  }

  @override
  Future<void> deleteConversation(String id) async {
    try {
      await _dio.delete('/api/conversations/$id');
    } on DioException catch (e) {
      throw ApiException(_extractError(e));
    }
  }

  @override
  Future<AdminStats> getAdminStats() async {
    try {
      final resp = await _dio.get('/api/admin/stats');
      final data = resp.data as Map<String, dynamic>;
      return AdminStats(
        totalConversations: data['total_conversations'],
        totalMessages: data['total_messages'],
        userMessages: data['user_messages'],
        assistantMessages: data['assistant_messages'],
        messagesLast24h: data['messages_last_24h'],
        estimatedTokens: data['estimated_tokens'],
        estimatedCostUsd: (data['estimated_cost_usd'] as num).toDouble(),
        requestsByDay: (data['requests_by_day'] as List)
            .map((e) => DailyCount(date: e['date'], count: e['count']))
            .toList(),
      );
    } on DioException catch (e) {
      throw ApiException(_extractError(e));
    }
  }

  String _extractError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Превышено время ожидания ответа';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'Нет подключения к интернету';
    }
    final data = e.response?.data;
    if (data is Map && data['error'] != null) {
      return data['error'];
    }
    return 'Произошла ошибка, попробуйте ещё раз';
  }
}