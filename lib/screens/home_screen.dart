import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'profile_screen.dart';
import 'personalized_diet_screen.dart';
import 'my_workouts_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key}); // ✅ CONST RESTAURADO

  static const Color cleverBlue = Color(0xFF1E5AA8);
  static const Color fitGreen = Color(0xFF7BC043);

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 900;

          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xFFE5E5E5),
                  Color(0xFFF2F2F2),
                  Colors.white,
                ],
              ),
            ),
            child: Row(
              children: [
                if (isDesktop)
                  Expanded(
                    flex: 6,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 40),
                      child: Image.asset(
                        'assets/images/login_female.png',
                        fit: BoxFit.fitHeight,
                        height: MediaQuery.of(context).size.height,
                      ),
                    ),
                  ),

                Expanded(
                  flex: 5,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/images/logo.png',
                              height: isDesktop ? 200 : 140,
                            ),

                            const SizedBox(height: 24),

                            Text(
                              'Bienvenido 👋',
                              style: GoogleFonts.poppins(
                                fontSize: isDesktop ? 32 : 26,
                                fontWeight: FontWeight.w800,
                                color: cleverBlue,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              user?.email ?? '',
                              style: GoogleFonts.montserrat(
                                fontSize: 14,
                                color: Colors.black54,
                              ),
                            ),

                            const SizedBox(height: 32),

                            _HomeLink(
                              text: 'Mi perfil',
                              icon: Icons.person,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const ProfileScreen(),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 16),

                            _HomeLink(
                              text: 'Mi dieta personalizada',
                              icon: Icons.restaurant,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const PersonalizedDietScreen(),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 16),

                            _HomeLink(
                              text: 'Mis rutinas',
                              icon: Icons.fitness_center,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const MyWorkoutsScreen(),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 32),

                            TextButton.icon(
                              onPressed: () => _logout(context),
                              icon: const Icon(Icons.logout),
                              label: const Text('Cerrar sesión'),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.redAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HomeLink extends StatelessWidget {
  final String text;
  final IconData icon;
  final VoidCallback onTap;

  const _HomeLink({
    required this.text,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: HomeScreen.fitGreen),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                text,
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }
}
