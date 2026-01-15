import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MyWorkoutsScreen extends StatelessWidget {
  const MyWorkoutsScreen({super.key});

  static const Color cleverBlue = Color(0xFF1E5AA8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis rutinas'),
      ),
      body: Center(
        child: Text(
          'Aquí irán tus rutinas 💪',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: cleverBlue,
          ),
        ),
      ),
    );
  }
}
