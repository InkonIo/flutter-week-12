// dart, flutter, admin dashboard screen, lib/src/presentation/screens/admin_screen.dart
import 'package:flutter/material.dart';
import '../../domain/chat_repository.dart';
import '../../domain/entities.dart';

class AdminScreen extends StatefulWidget {
  final ChatRepository repository;
  const AdminScreen({super.key, required this.repository});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  AdminStats? _stats;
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
      final stats = await widget.repository.getAdminStats();
      setState(() => _stats = stats);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Панель администратора'),
        actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Row(
                        children: [
                          Expanded(child: _StatCard(label: 'Диалогов', value: '${_stats!.totalConversations}')),
                          const SizedBox(width: 12),
                          Expanded(child: _StatCard(label: 'Сообщений', value: '${_stats!.totalMessages}')),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _StatCard(label: 'За 24ч', value: '${_stats!.messagesLast24h}')),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatCard(
                              label: 'От юзеров / от AI',
                              value: '${_stats!.userMessages} / ${_stats!.assistantMessages}',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _StatCard(label: '~Токенов', value: '${_stats!.estimatedTokens}')),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatCard(
                              label: '~Расходы на API',
                              value: '\$${_stats!.estimatedCostUsd.toStringAsFixed(4)}',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Text('Активность за 7 дней', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 8),
                      if (_stats!.requestsByDay.isEmpty)
                        const Text('Нет данных за последнюю неделю', style: TextStyle(color: Colors.black54)),
                      ..._stats!.requestsByDay.map(
                        (d) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              SizedBox(width: 100, child: Text(d.date)),
                              Expanded(
                                child: LinearProgressIndicator(
                                  value: (d.count / _maxCount()).clamp(0.0, 1.0),
                                  minHeight: 10,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text('${d.count}'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  double _maxCount() {
    if (_stats == null || _stats!.requestsByDay.isEmpty) return 1;
    final m = _stats!.requestsByDay.map((e) => e.count).reduce((a, b) => a > b ? a : b);
    return m == 0 ? 1 : m.toDouble();
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.deepPurple.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54, fontSize: 13)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
