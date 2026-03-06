import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const TravelApp());
}

class TravelApp extends StatelessWidget {
  const TravelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Travel App API',
      theme: ThemeData(
        primarySwatch: Colors.teal, // Đổi màu chủ đạo thành Teal (xanh ngọc)
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}