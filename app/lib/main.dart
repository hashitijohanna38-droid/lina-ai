import 'package:flutter/material.dart';

import 'screens/editor_screen.dart';

void main() {
  runApp(const LinaAiApp());
}

class LinaAiApp extends StatelessWidget {
  const LinaAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lina AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)),
      ),
      home: const EditorScreen(),
    );
  }
}
