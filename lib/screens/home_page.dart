import 'package:flutter/material.dart';

// IMPORT 6 FILE CỦA BẠN
import 'weeklytimeable.dart';
import 'notification_page.dart';
import 'sendreport.dart';
import 'mark.dart';
import 'attendance.dart';
import 'exam_schedule.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f6fa),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _header(),
              const SizedBox(height: 16),
              _notificationBanner(),
              const SizedBox(height: 20),
              _featureContainer(context),
              const SizedBox(height: 20),
              _dailyQuote(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  /* ================= HEADER ================= */

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.orange,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: const Column(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: Colors.white,
            child: Icon(Icons.person, size: 36, color: Colors.orange),
          ),
          SizedBox(height: 10),
          Text(
            'Le Van Luong',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'MSSV: 123456 | Lớp: SE1889',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  /* ================= BANNER ================= */

  Widget _notificationBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        children: [
          Icon(Icons.campaign, color: Colors.orange, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Bạn có 2 thông báo mới. Kiểm tra ngay!',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  /* ================= GRID 6 BUTTON ================= */

  Widget _featureContainer(BuildContext context) {
    final features = [
      {'icon': Icons.description, 'title': 'Gửi đơn'},
      {'icon': Icons.calendar_today, 'title': 'Lịch học'},
      {'icon': Icons.notifications, 'title': 'Thông báo'},
      {'icon': Icons.bar_chart, 'title': 'Điểm số'},
      {'icon': Icons.event, 'title': 'Lịch thi'},
      {'icon': Icons.check_circle, 'title': 'Điểm danh'},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: GridView.builder(
          itemCount: features.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            return _AnimatedFeatureButton(
              icon: features[index]['icon'] as IconData,
              title: features[index]['title'] as String,
              onTap: () => _navigate(context, index),
            );
          },
        ),
      ),
    );
  }

  /* ================= ĐIỀU HƯỚNG ================= */

  void _navigate(BuildContext context, int index) {
    switch (index) {
      case 0:
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const Sendreport()));
        break;
      case 1:
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const Weeklytimetable()));
        break;
      case 2:
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const NotificationPage()));
        break;
      case 3:
        Navigator.push(
            context, MaterialPageRoute(builder: (_) => const Mark()));
        break;
      case 4:
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const ExamSchedule()));
        break;
      case 5:
        Navigator.push(
            context, MaterialPageRoute(builder: (_) => const Attendance()));
        break;
    }
  }

  /* ================= LỜI CHÚC ================= */

  Widget _dailyQuote() {
    final now = DateTime.now();
    final weekday = _getWeekday(now.weekday);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            '--- $weekday ---',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Hôm nay là một ngày tuyệt vời để tiến bộ hơn hôm qua ✨',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }

  String _getWeekday(int day) {
    const days = [
      '',
      'Thứ Hai',
      'Thứ Ba',
      'Thứ Tư',
      'Thứ Năm',
      'Thứ Sáu',
      'Thứ Bảy',
      'Chủ Nhật'
    ];
    return days[day];
  }
}

/* ================= BUTTON CÓ ANIMATION ================= */

class _AnimatedFeatureButton extends StatefulWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _AnimatedFeatureButton({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  State<_AnimatedFeatureButton> createState() =>
      _AnimatedFeatureButtonState();
}

class _AnimatedFeatureButtonState extends State<_AnimatedFeatureButton> {
  double scale = 1.0;
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() {
          scale = 0.92;
          pressed = true;
        });
      },
      onTapUp: (_) {
        setState(() {
          scale = 1.0;
          pressed = false;
        });
        widget.onTap();
      },
      onTapCancel: () {
        setState(() {
          scale = 1.0;
          pressed = false;
        });
      },
      child: AnimatedScale(
        scale: scale,
        duration: const Duration(milliseconds: 100),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: pressed ? Colors.orange.withOpacity(0.15) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: pressed ? Colors.orange : Colors.grey.shade200),
            boxShadow: pressed
                ? [
              const BoxShadow(
                color: Colors.orangeAccent,
                blurRadius: 12,
                offset: Offset(0, 4),
              )
            ]
                : [],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, size: 26, color: Colors.orange),
              const SizedBox(height: 6),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}