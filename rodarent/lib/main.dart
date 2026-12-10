
import 'package:flutter/material.dart';
import 'screens/chatbot_screen.dart';

void main() {
  runApp(const RodaRentApp());
}

class RodaRentApp extends StatelessWidget {
  const RodaRentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RodaRent',
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      home: const ChatbotScreen(),
    );
  }
}
