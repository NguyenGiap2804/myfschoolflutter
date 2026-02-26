import 'package:flutter/material.dart';
import 'screens/fpt_sign_in_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Đăng Nhập',
      home: const FptSignInScreen(),
    );
  }
}
