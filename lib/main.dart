import 'package:flutter/material.dart';
import 'package:flutter_chat_bubble/chat_bubble.dart';
import 'api/chat-service.dart';

class ChatMessage {
  final String text;
  final String role;

  ChatMessage({required this.text, required this.role});

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(text: json['content'], role: json['role']);
  }
}

void main() {
  runApp(const ChatApp());
}

class ChatApp extends StatelessWidget {
  const ChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chatbot Restaurante',
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.deepPurple,
      ),
      home: const ChatScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ApiService _apiService = ApiService();
  List<ChatMessage> _messages = [];
  bool _isLoading = false;

  void _sendMessage() async {
    if (_controller.text.isEmpty) return;

    final userMessageText = _controller.text;
    _controller.clear();

    setState(() {
      // Añadimos el mensaje del usuario a la lista localmente para una respuesta visual instantánea
      _messages.add(ChatMessage(text: userMessageText, role: 'user'));
      _isLoading = true;
    });

    try {
      final response = await _apiService.sendMessage(
        userMessageText,
        _messages.sublist(0, _messages.length - 1),
      );

      final List<dynamic> historyFromServer = response['history'];

      setState(() {
        _messages = historyFromServer
            .map((item) => ChatMessage.fromJson(item))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _messages.add(
          ChatMessage(
            text: "Error de conexión. Inténtalo de nuevo.",
            role: 'assistant',
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menú - Restaurante'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isUser = message.role == 'user';

                return ChatBubble(
                  clipper: ChatBubbleClipper1(
                    type: isUser
                        ? BubbleType.sendBubble
                        : BubbleType.receiverBubble,
                  ),
                  alignment: isUser ? Alignment.topRight : Alignment.topLeft,
                  margin: const EdgeInsets.only(top: 10, right: 10, left: 10),
                  backGroundColor: isUser
                      ? Colors.deepPurple
                      : Colors.grey[800],
                  child: Text(
                    message.text,
                    style: const TextStyle(color: Colors.white),
                  ),
                );
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: CircularProgressIndicator(),
            ),
          _buildTextComposer(),
        ],
      ),
    );
  }

  Widget _buildTextComposer() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              onSubmitted: (_) => _sendMessage(),
              decoration: InputDecoration(
                hintText: 'Escribe tu pregunta...',
                filled: true,
                fillColor: Colors.grey[850],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: _isLoading ? null : _sendMessage,
            style: IconButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
