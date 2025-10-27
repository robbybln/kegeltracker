import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/new_training_screen.dart';

void main() {
  runApp(const KegelTrackerApp());
}

class KegelTrackerApp extends StatelessWidget {
  const KegelTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final lightScheme = ColorScheme.fromSeed(
      seedColor: Colors.green,
      brightness: Brightness.light,
    );

    final darkScheme = ColorScheme.fromSeed(
      seedColor: Colors.green,
      brightness: Brightness.dark,
    );

    return MaterialApp(
      title: 'KegelTracker',
      debugShowCheckedModeBanner: false,

      // Helles Theme
      theme: ThemeData(useMaterial3: true, colorScheme: lightScheme),

      // Dunkles Theme
      darkTheme: ThemeData(useMaterial3: true, colorScheme: darkScheme),

      // Automatisch: nimm, was das Gerät eingestellt hat
      themeMode: ThemeMode.system,

      initialRoute: '/',
      routes: {
        '/': (ctx) => const HomeScreen(),
        '/new': (ctx) => const NewTrainingScreen(),
      },
    );
  }
}
