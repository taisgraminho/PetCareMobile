
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const PetCareApp());
}

class PetCareApp extends StatelessWidget {
  const PetCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PetCare',

      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7656A5),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F6FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF7656A5),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),

      home: const LayoutMobile(),
    );
  }
}

class LayoutMobile extends StatelessWidget {
  const LayoutMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFECE8F1),
      body: Center(
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(
            maxWidth: 430,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F6FB),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 18,
                offset: const Offset(0, 0),
              ),
            ],
          ),
          child: const HomeScreen(),
        ),
      ),
    );
  }
}
