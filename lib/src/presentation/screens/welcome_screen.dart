// dart, flutter, welcome screen, lib/src/presentation/screens/welcome_screen.dart
import 'package:flutter/material.dart';
import '../../domain/chat_repository.dart';
import 'chat_screen.dart';

class WelcomeScreen extends StatelessWidget {
  final ChatRepository repository;
  const WelcomeScreen({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.smart_toy_outlined, size: 96, color: Colors.deepPurple),
              const SizedBox(height: 16),
              const Text(
                'Мой AI-помощник',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                'Задавай вопросы, получай ответы в реальном времени, '
                'выбирай роль помощника и сохраняй историю диалогов.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(repository: repository, conversationId: null),
                      ),
                    );
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Начать общение'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
