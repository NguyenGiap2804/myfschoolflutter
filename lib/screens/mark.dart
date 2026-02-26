import 'package:flutter/material.dart';

class Mark extends StatelessWidget {
  const Mark({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Điểm số')),
      body: const Center(
        child: Text('Trang Điểm số'),
      ),
    );
  }
}