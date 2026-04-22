import 'package:flutter/material.dart';
import 'package:myfschools/presentation/pages/chat/chat_list_page.dart';

class TeacherWrapperScreen extends StatefulWidget {
  final String userId;
  final String fullName;
  final String email;

  const TeacherWrapperScreen({
    super.key,
    required this.userId,
    required this.fullName,
    required this.email,
  });

  @override
  State<TeacherWrapperScreen> createState() => _TeacherWrapperScreenState();
}

class _TeacherWrapperScreenState extends State<TeacherWrapperScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Scaffold UI responsive for web
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    Widget body = _currentIndex == 0
        ? Center(
            child: Text('Chào mừng Giáo viên: ${widget.fullName}\nEmail: ${widget.email}',
                style: const TextStyle(fontSize: 24)),
          )
        : ChatListPage(currentUserId: int.tryParse(widget.userId) ?? 0);

    if (isDesktop) {
      return Scaffold(
        appBar: AppBar(title: const Text('Teacher Dashboard (Web)')),
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _currentIndex,
              onDestinationSelected: (int index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.dashboard),
                  selectedIcon: Icon(Icons.dashboard_rounded),
                  label: Text('Tổng quan'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.chat),
                  selectedIcon: Icon(Icons.chat_bubble),
                  label: Text('Chat với Phụ huynh'),
                ),
              ],
            ),
            const VerticalDivider(thickness: 1, width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Teacher Dashboard')),
      body: body,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Tổng quan'),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Tin nhắn'),
        ],
      ),
    );
  }
}
