import 'package:flutter/material.dart';
import 'package:myfschools/data/datasources/chat_api.dart';
import 'chat_detail_page.dart';

class ChatListPage extends StatefulWidget {
  final int currentUserId;
  const ChatListPage({super.key, required this.currentUserId});

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  List<dynamic> _conversations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    final convs = await ChatApi.getConversations(widget.currentUserId);
    setState(() {
      _conversations = convs;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_conversations.isEmpty) {
      return const Center(child: Text('Chưa có tin nhắn nào.'));
    }

    return ListView.builder(
      itemCount: _conversations.length,
      itemBuilder: (context, index) {
        final conv = _conversations[index];
        final partnerName = conv['chatPartnerName'] ?? 'Người dùng';
        final lastMsg = conv['lastMessageText'] ?? 'Chưa có tin nhắn';
        
        return ListTile(
          leading: CircleAvatar(
             backgroundColor: Colors.blue.shade100,
             child: Text(partnerName[0].toUpperCase(), style: const TextStyle(color: Colors.blue)),
          ),
          title: Text(partnerName, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(lastMsg, maxLines: 1, overflow: TextOverflow.ellipsis),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatDetailPage(
                  conversationId: conv['conversationID'],
                  currentUserId: widget.currentUserId,
                  partnerName: partnerName,
                ),
              ),
            ).then((_) => _loadConversations()); // reload khi quay lại
          },
        );
      },
    );
  }
}
