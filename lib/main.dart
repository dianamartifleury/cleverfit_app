import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'theme/cleverfit_theme.dart';
import 'firebase_options.dart';
import 'auth/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const CleverFitApp());
}

class CleverFitApp extends StatelessWidget {
  const CleverFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AuthGate(), // 👈 CLAVE
      theme: CleverFitTheme.lightTheme,
    );
  }
}


