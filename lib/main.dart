import 'package:flutter/material.dart';
import 'screens/welcome_screen.dart'; // ایمپورت صفحه ورود جدید

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'World Cup 2026',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Vazir', // یا هر فونتی که در پروژه داری، در غیر این صورت این خط را پاک کن
        useMaterial3: true,
      ),
      home: const WelcomeScreen(), // قرار دادن صفحه ورود به عنوان صفحه اول
    );
  }
}