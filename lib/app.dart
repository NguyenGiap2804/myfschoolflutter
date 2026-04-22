import 'package:flutter/material.dart';
import 'package:myfschools/data/datasources/api_service.dart';
import 'package:myfschools/presentation/pages/mobile_auth_gate.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MyFSchools',
      navigatorKey: ApiService.navigatorKey,
      scaffoldMessengerKey: ApiService.scaffoldMessengerKey,
      home: const MobileAuthGate(),
    );
  }
}
