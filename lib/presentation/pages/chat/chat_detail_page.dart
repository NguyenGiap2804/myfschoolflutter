import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';
import 'package:myfschools/data/datasources/chat_api.dart';
import 'package:myfschools/data/datasources/api_service.dart';

class ChatDetailPage extends StatefulWidget {
  final int conversationId;
  final int currentUserId;
  final String partnerName;

  const ChatDetailPage({
    super.key,
    required this.conversationId,
    required this.currentUserId,
    required this.partnerName,
  });

  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage> {
  final TextEditingController _msgController = TextEditingController();
  List<dynamic> _messages = [];
  StompClient? stompClient;

  @override
  void initState() {
    super.initState();
    _loadHistory();
    _connectWebSocket();
  }

  Future<void> _loadHistory() async {
    final msgs = await ChatApi.getMessages(widget.conversationId);
    setState(() => _messages = msgs.reversed.toList());
  }

  void _connectWebSocket() {
    // Convert e.g., http://10.0.2.2:8080/api -> ws://10.0.2.2:8080/ws-chat
    final wsUrl = ApiService.baseUrl.replaceFirst('http', 'ws').replaceAll('/api', '/ws-chat');
    stompClient = StompClient(
      config: StompConfig(
        url: wsUrl,
        onConnect: onConnect,
        onWebSocketError: (dynamic error) => debugPrint(error.toString()),
      ),
    );
    stompClient?.activate();
  }

  void onConnect(StompFrame frame) {
    stompClient?.subscribe(
      destination: '/topic/conversation/${widget.conversationId}',
      callback: (frame) {
        if (frame.body != null) {
          final newMsg = jsonDecode(frame.body!);
          setState(() {
            _messages.insert(0, newMsg); // insert at top because list is reversed
          });
        }
      },
    );
  }

  void _sendMessage() {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;
    
    final payload = jsonEncode({
      'conversationID': widget.conversationId,
      'senderID': widget.currentUserId,
      'messageText': text,
    });
    
    stompClient?.send(
      destination: '/app/chat.sendMessage',
      body: payload,
    );
    _msgController.clear();
  }

  @override
  void dispose() {
    stompClient?.deactivate();
    _msgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.partnerName)),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isMe = msg['senderID'] == widget.currentUserId;
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                    decoration: BoxDecoration(
                      color: isMe ? const Color(0xFF3498DB) : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      msg['messageText'],
                      style: TextStyle(color: isMe ? Colors.white : Colors.black87),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            color: Colors.white,
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      decoration: InputDecoration(
                        hintText: 'Nhập tin nhắn...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: const Color(0xFF3498DB),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white, size: 20),
                      onPressed: _sendMessage,
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
