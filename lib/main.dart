import 'package:flutter/material.dart';
import 'app.dart'; // [AUDIT C1] Fix wrong package name

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}