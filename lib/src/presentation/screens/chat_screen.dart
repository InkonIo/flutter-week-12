// dart, flutter, chat screen, lib/src/presentation/screens/chat_screen.dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../domain/chat_repository.dart';
import '../../domain/entities.dart';
import '../widgets/message_bubble.dart';
import '../widgets/typing_indicator.dart';
import 'admin_screen.dart';
import 'history_screen.dart';

class ChatScreen extends StatefulWidget {
  final ChatRepository repository;
  final String? conversationId;
  const ChatScreen({super.key, required this.repository, required this.conversationId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String? _conversationId;
  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _isLoadingHistory = false;
  String? _role;

  final ImagePicker _imagePicker = ImagePicker();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;

  final List<String> _roles = ['преподаватель', 'программист', 'переводчик', 'консультант'];

  @override
  void initState() {
    super.initState();
    _conversationId = widget.conversationId;
    if (_conversationId != null) {
      _loadHistory();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _speech.stop();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoadingHistory = true);
    try {
      final messages = await widget.repository.getConversation(_conversationId!);
      setState(() => _messages = messages);
    } on ApiException catch (e) {
      _showError(e.message);
    } finally {
      setState(() => _isLoadingHistory = false);
    }
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isLoading) return;

    setState(() {
      _messages.add(ChatMessage(role: 'user', content: text, createdAt: DateTime.now()));
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final reply = await widget.repository.sendMessage(text, conversationId: _conversationId, role: _role);
      _conversationId = reply.conversationId;
      setState(() {
        _messages.add(ChatMessage(role: 'assistant', content: reply.reply, createdAt: DateTime.now()));
      });
      _controller.clear();
    } on ApiException catch (e) {
      _showError(e.message);
    } finally {
      setState(() => _isLoading = false);
      _scrollToBottom();
    }
  }

  Future<void> _pickAndSendImage(ImageSource source) async {
    final picked = await _imagePicker.pickImage(source: source, imageQuality: 80);
    if (picked == null || _isLoading) return;

    final question = _controller.text.trim().isEmpty ? 'Что изображено на этой картинке?' : _controller.text.trim();

    setState(() {
      _messages.add(ChatMessage(role: 'user', content: '[фото] $question', createdAt: DateTime.now()));
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final reply = await widget.repository.sendImageMessage(
        picked.path,
        message: question,
        conversationId: _conversationId,
        role: _role,
      );
      _conversationId = reply.conversationId;
      setState(() {
        _messages.add(ChatMessage(role: 'assistant', content: reply.reply, createdAt: DateTime.now()));
      });
      _controller.clear();
    } on ApiException catch (e) {
      _showError(e.message);
    } finally {
      setState(() => _isLoading = false);
      _scrollToBottom();
    }
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
      return;
    }

    final available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'notListening' && mounted) setState(() => _isListening = false);
      },
      onError: (error) {
        if (mounted) {
          setState(() => _isListening = false);
          _showError('Голосовой ввод недоступен: ${error.errorMsg}');
        }
      },
    );

    if (!available) {
      _showError('Микрофон недоступен или нет разрешения');
      return;
    }

    setState(() => _isListening = true);
    _speech.listen(
      localeId: 'ru_RU',
      onResult: (result) {
        setState(() => _controller.text = result.recognizedWords);
      },
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(label: 'Повторить', onPressed: _send),
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мой AI-помощник'),
        actions: [
          DropdownButton<String>(
            value: _role,
            hint: const Text('Роль', style: TextStyle(color: Colors.white)),
            dropdownColor: Colors.deepPurple,
            underline: const SizedBox(),
            icon: const Icon(Icons.expand_more, color: Colors.white),
            items: _roles
                .map((r) => DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(color: Colors.white))))
                .toList(),
            onChanged: (v) => setState(() => _role = v),
          ),
          IconButton(
            icon: const Icon(Icons.admin_panel_settings_outlined),
            tooltip: 'Админка',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AdminScreen(repository: widget.repository)),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () async {
              final selectedId = await Navigator.push<String>(
                context,
                MaterialPageRoute(builder: (_) => HistoryScreen(repository: widget.repository)),
              );
              if (selectedId == 'new') {
                setState(() {
                  _conversationId = null;
                  _messages = [];
                });
              } else if (selectedId != null) {
                setState(() {
                  _conversationId = selectedId;
                  _messages = [];
                });
                _loadHistory();
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoadingHistory
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? const Center(
                        child: Text('Пока нет сообщений.\nНапиши что-нибудь!', textAlign: TextAlign.center),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(12),
                        itemCount: _messages.length + (_isLoading ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == _messages.length) {
                            return const TypingIndicator();
                          }
                          return MessageBubble(message: _messages[index]);
                        },
                      ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Прикрепить фото',
                    icon: const Icon(Icons.photo_camera_outlined),
                    onPressed: _isLoading
                        ? null
                        : () => showModalBottomSheet(
                              context: context,
                              builder: (_) => SafeArea(
                                child: Wrap(children: [
                                  ListTile(
                                    leading: const Icon(Icons.photo_library_outlined),
                                    title: const Text('Из галереи'),
                                    onTap: () {
                                      Navigator.pop(context);
                                      _pickAndSendImage(ImageSource.gallery);
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(Icons.camera_alt_outlined),
                                    title: const Text('Снять фото'),
                                    onTap: () {
                                      Navigator.pop(context);
                                      _pickAndSendImage(ImageSource.camera);
                                    },
                                  ),
                                ]),
                              ),
                            ),
                  ),
                  IconButton(
                    tooltip: 'Голосовой ввод',
                    icon: Icon(_isListening ? Icons.mic : Icons.mic_none, color: _isListening ? Colors.red : null),
                    onPressed: _isLoading ? null : _toggleListening,
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Напиши сообщение...',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _isLoading ? null : _send,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}