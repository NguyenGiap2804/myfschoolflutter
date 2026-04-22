import 'package:flutter/material.dart';
import 'package:myfschools/presentation/pages/parent_children_page.dart';
import 'package:myfschools/presentation/pages/parent_dashboard_page.dart';
import 'package:myfschools/presentation/pages/parent_notifications_page.dart';
import 'package:myfschools/presentation/pages/profile_page.dart';

class ParentWrapperScreen extends StatefulWidget {
  final String userId;
  final String fullName;
  final String email;

  const ParentWrapperScreen({
    super.key,
    required this.userId,
    required this.fullName,
    required this.email,
  });

  @override
  State<ParentWrapperScreen> createState() => _ParentWrapperScreenState();
}

class _ParentWrapperScreenState extends State<ParentWrapperScreen> {
  int _currentIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      ParentDashboardPage(fullName: widget.fullName, email: widget.email),
      const ParentChildrenPage(),
      const ParentNotificationsPage(),
      ProfilePage(
        fullName: widget.fullName,
        email: widget.email,
        roleLabel: 'Phụ huynh học sinh',
        roleIcon: Icons.family_restroom,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final body = _pages[_currentIndex];
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) {
                setState(() => _currentIndex = index);
              },
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.dashboard_rounded),
                  label: Text('Tổng quan'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.people_alt_rounded),
                  label: Text('Con của tôi'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.notifications_rounded),
                  label: Text('Thông báo'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  label: Text('Hồ sơ'),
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
      body: body,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF2ECC71),
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_rounded),
            label: 'Tổng quan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_alt_rounded),
            label: 'Con của tôi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_rounded),
            label: 'Thông báo',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Hồ sơ',
          ),
        ],
      ),
    );
  }
}
