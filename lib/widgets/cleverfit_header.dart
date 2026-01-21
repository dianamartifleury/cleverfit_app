import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../screens/home_screen.dart';
import '../screens/personalized_diet_screen.dart';
import '../screens/my_workouts_screen.dart';

class CleverFitHeader extends StatelessWidget {
  final bool showBack;

  CleverFitHeader({Key? key, this.showBack = false}) : super(key: key);

  static const Color cleverBlue = Color(0xFF1E5AA8);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 110,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            if (showBack)
              IconButton(
                icon: const Icon(Icons.arrow_back, color: cleverBlue),
                onPressed: () => Navigator.pop(context),
              )
            else
              const SizedBox(width: 48),

            Expanded(
              child: Center(
                child: Image.asset(
                  'assets/images/logo.png',
                  height: 150,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            PopupMenuButton<int>(
              color: Colors.white,
              icon: const Icon(Icons.menu, color: cleverBlue),
              onSelected: (value) async {
                switch (value) {
                  case 0:
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => HomeScreen()),
                    );
                    break;
                  case 1:
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PersonalizedDietScreen(),
                      ),
                    );
                    break;
                  case 2:
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MyWorkoutsScreen(),
                      ),
                    );
                    break;
                  case 3:
                    await FirebaseAuth.instance.signOut();
                    Navigator.popUntil(context, (r) => r.isFirst);
                    break;
                }
              },
              itemBuilder: (_) => [
                _item(0, 'Inicio'),
                _item(1, 'Mi dieta'),
                _item(2, 'Mis rutinas'),
                const PopupMenuDivider(),
                _item(3, 'Cerrar sesión', logout: true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<int> _item(int v, String t, {bool logout = false}) {
    return PopupMenuItem(
      value: v,
      child: Text(
        t,
        style: GoogleFonts.montserrat(
          color: logout ? Colors.red : cleverBlue,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
