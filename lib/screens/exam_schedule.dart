import 'package:flutter/material.dart';

class ExamSchedule extends StatelessWidget {
  const ExamSchedule({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lịch thi')),
      body: const Center(
        child: Text('Trang Lịch thi'),
      ),
    );
  }
}