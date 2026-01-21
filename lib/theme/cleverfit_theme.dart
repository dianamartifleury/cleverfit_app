import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
class CleverFitTheme {
  static const Color cleverBlue = Color(0xFF1E5AA8);
  static const Color fitGreen = Color(0xFF7BC043);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: false,


    scaffoldBackgroundColor: Colors.white,
    primaryColor: cleverBlue,

    textTheme: TextTheme(
      headlineLarge: GoogleFonts.poppins(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: cleverBlue,
      ),
      headlineMedium: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: cleverBlue,
      ),
      bodyLarge: GoogleFonts.montserrat(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: Colors.white,
      ),
      bodyMedium: GoogleFonts.montserrat(
        fontSize: 12,
        color: Colors.white70,
      ),
    ),
  



    // 🔘 BOTONES
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: cleverBlue,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        textStyle: GoogleFonts.montserrat(
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),

    // ☑️ CHECKBOX
    checkboxTheme: CheckboxThemeData(
      fillColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return Colors.white; // fondo blanco
        }
        return Colors.transparent;
      }),
      checkColor: MaterialStateProperty.all(fitGreen), // ✔ verde
      side: const BorderSide(color: fitGreen, width: 1.5),
    ),

    // 🔘 RADIO
    radioTheme: RadioThemeData(
      fillColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return fitGreen; // interior verde
        }
        return Colors.white; // borde blanco
      }),
    ),
  );
}