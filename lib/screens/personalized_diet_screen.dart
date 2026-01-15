import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PersonalizedDietScreen extends StatelessWidget {
  const PersonalizedDietScreen({super.key});

  static const Color cleverBlue = Color(0xFF1E5AA8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi dieta personalizada'),
      ),
      body: Center(
        child: Text(
          'Aquí irá tu dieta personalizada 🥗',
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
