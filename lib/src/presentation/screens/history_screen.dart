// dart, flutter, chat history screen, lib/src/presentation/screens/history_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/chat_repository.dart';
import '../../domain/entities.dart';

class HistoryScreen extends StatefulWidget {
  final ChatRepository repository;
  const HistoryScreen({super.key, required this.repository});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<ConversationSummary> _conversations = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final list = await widget.repository.getConversations();
      setState(() => _conversations = list);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _delete(String id) async {
    try {
      await widget.repository.deleteConversation(id);
      setState(() => _conversations.removeWhere((c) => c.id == id));
    } on ApiException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('История чатов'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Новый чат',
            onPressed: () => Navigator.pop(context, 'new'),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _conversations.isEmpty
                  ? const Center(child: Text('Диалогов пока нет'))
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        itemCount: _conversations.length,
                        itemBuilder: (context, index) {
                          final c = _conversations[index];
                          return Dismissible(
                            key: ValueKey(c.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            onDismissed: (_) => _delete(c.id),
                            child: ListTile(
                              title: Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                              subtitle: Text(DateFormat('dd.MM.yyyy HH:mm').format(c.createdAt)),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => Navigator.pop(context, c.id),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
