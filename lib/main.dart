import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const ProviderScope(child: KegelTrackerApp()));
}

class KegelTrackerApp extends StatelessWidget {
  const KegelTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final lightScheme = ColorScheme.fromSeed(
      seedColor: Colors.red,
      brightness: Brightness.light,
    );

    final darkScheme = ColorScheme.fromSeed(
      seedColor: Colors.red,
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

      home: const HomeScreen(),
    );
  }
}
