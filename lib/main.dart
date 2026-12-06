import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() => runApp(const StudyTasksApp());

class StudyTasksApp extends StatelessWidget {
  const StudyTasksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyTasks',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}