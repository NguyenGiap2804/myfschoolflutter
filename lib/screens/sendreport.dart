import 'package:flutter/material.dart';

class Sendreport extends StatelessWidget {
  const Sendreport({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gửi đơn')),
      body: const Center(
        child: Text('Trang Gửi đơn'),
      ),
    );
  }
}