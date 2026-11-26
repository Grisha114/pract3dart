import 'package:flutter/material.dart';
import 'notes_screen.dart';

void main() {
  runApp(const NotesApp());
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Заметки',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8065B5),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F5FC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8F5FC),
          foregroundColor: Color(0xFF352B45),
          elevation: 0,
        ),
      ),
      home: const NotesScreen(),
    );
  }
}
