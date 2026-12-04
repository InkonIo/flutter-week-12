// dart, flutter, app entrypoint, lib/main.dart
import 'package:flutter/material.dart';
import 'src/data/chat_repository_impl.dart';
import 'src/presentation/screens/welcome_screen.dart';

void main() {
  runApp(const MyAiAssistantApp());
}

class MyAiAssistantApp extends StatelessWidget {
  const MyAiAssistantApp({super.key});

  @override
  Widget build(BuildContext context) {
    // один инстанс репозитория на всё приложение — прокидывается в экраны конструктором
    final repository = ChatRepositoryImpl();

    return MaterialApp(
      title: 'Мой AI-помощник',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
        ),
      ),
      home: WelcomeScreen(repository: repository),
    );
  }
}
