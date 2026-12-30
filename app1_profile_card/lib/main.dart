
import 'package:flutter/material.dart';
import 'screens/profile_screen.dart';

void main() {
  runApp(const StudentDigitalID());
}

class StudentDigitalID extends StatefulWidget {
  const StudentDigitalID({super.key});

  @override
  State<StudentDigitalID> createState() => _StudentDigitalIDState();
}

class _StudentDigitalIDState extends State<StudentDigitalID> {
  bool isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Student Digital ID',
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF4F7FC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2457C5),
        ),
      ),

      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6D94FF),
          brightness: Brightness.dark,
        ),
      ),

      home: ProfileScreen(
        isDarkMode: isDarkMode,
        onThemeChanged: (value) {
          setState(() {
            isDarkMode = value;
          });
        },
      ),
    );
  }
}
