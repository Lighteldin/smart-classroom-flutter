// Smart Classroom IoT app - entry point.
// Owner: M2 (Flutter core)

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/auth_gate.dart';
import 'theme_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SmartClassroomApp());
}

class SmartClassroomApp extends StatefulWidget {
  const SmartClassroomApp({super.key});

  @override
  State<SmartClassroomApp> createState() => _SmartClassroomAppState();
}

class _SmartClassroomAppState extends State<SmartClassroomApp> {
  final _theme = ThemeController();

  @override
  void initState() {
    super.initState();
    _theme.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _theme.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: _theme,
      child: MaterialApp(
        title: 'Smart Classroom',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
        darkTheme: ThemeData(
          colorSchemeSeed: Colors.teal,
          brightness: Brightness.dark,
          useMaterial3: true,
        ),
        themeMode: _theme.mode,
        home: const AuthGate(),
      ),
    );
  }
}
