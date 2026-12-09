import 'package:flutter/material.dart';
import 'screens/assignment_list_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: '課題・提出期限管理',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF32685C)),
      scaffoldBackgroundColor: const Color(0xFFF6F8F6),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF6F8F6),
        foregroundColor: Color(0xFF193C33),
        centerTitle: false,
      ),
    ),
    home: const AssignmentListScreen(),
  );
}
