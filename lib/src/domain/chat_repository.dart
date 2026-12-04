// dart, flutter, domain repository contract, lib/src/domain/chat_repository.dart
import 'entities.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
}

abstract class ChatRepository {
  Future<ChatReply> sendMessage(String message, {String? conversationId, String? role});
  Future<ChatReply> sendImageMessage(
    String imagePath, {
    required String message,
    String? conversationId,
    String? role,
  });
  Future<List<ConversationSummary>> getConversations();
  Future<List<ChatMessage>> getConversation(String id);
  Future<void> deleteConversation(String id);
  Future<AdminStats> getAdminStats();
}