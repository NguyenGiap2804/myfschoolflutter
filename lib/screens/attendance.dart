import 'package:flutter/material.dart';

class Attendance extends StatelessWidget {
  const Attendance({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Báo cáo điểm danh')),
      body: const Center(
        child: Text('Trang Báo cáo điểm danh'),
      ),
    );
  }
}