// dart, flutter, domain entities, lib/src/domain/entities.dart

class ChatMessage {
  final String role;
  final String content;
  final DateTime createdAt;

  ChatMessage({required this.role, required this.content, required this.createdAt});
}

class ConversationSummary {
  final String id;
  final String title;
  final DateTime createdAt;

  ConversationSummary({required this.id, required this.title, required this.createdAt});
}

class ChatReply {
  final String reply;
  final String conversationId;

  ChatReply({required this.reply, required this.conversationId});
}

class AdminStats {
  final int totalConversations;
  final int totalMessages;
  final int userMessages;
  final int assistantMessages;
  final int messagesLast24h;
  final int estimatedTokens;
  final double estimatedCostUsd;
  final List<DailyCount> requestsByDay;

  AdminStats({
    required this.totalConversations,
    required this.totalMessages,
    required this.userMessages,
    required this.assistantMessages,
    required this.messagesLast24h,
    required this.estimatedTokens,
    required this.estimatedCostUsd,
    required this.requestsByDay,
  });
}

class DailyCount {
  final String date;
  final int count;

  DailyCount({required this.date, required this.count});
}