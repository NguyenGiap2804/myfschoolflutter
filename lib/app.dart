import 'package:flutter/material.dart';
import 'package:myfschools/data/datasources/api_service.dart'; // Nạp ApiService
import 'package:myfschools/presentation/pages/mobile_auth_gate.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Đăng Nhập',
      navigatorKey:
          ApiService.navigatorKey, // [AUDIT C4] Gắn key để redirect 401
      home: const MobileAuthGate(),
    );
  }
}
