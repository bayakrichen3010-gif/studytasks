import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() => runApp(const StudyTasksApp());

class StudyTasksApp extends StatefulWidget {
  const StudyTasksApp({super.key});

  // Permet à n'importe quel écran de changer le thème.
  static void toggleTheme(BuildContext context) {
    context.findAncestorStateOfType<_StudyTasksAppState>()?._toggleTheme();
  }

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  @override
  State<StudyTasksApp> createState() => _StudyTasksAppState();
}

class _StudyTasksAppState extends State<StudyTasksApp> {
  ThemeMode _mode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _mode = _mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyTasks',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: _mode,
      home: const HomeScreen(),
    );
  }
}
