import 'package:flutter/material.dart';

class Weeklytimetable extends StatelessWidget {
  const Weeklytimetable({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lịch học')),
      body: const Center(
        child: Text('Trang Lịch học'),
      ),
    );
  }
}