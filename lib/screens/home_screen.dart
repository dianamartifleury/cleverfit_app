import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'profile_screen.dart';
import 'personalized_diet_screen.dart';
import 'my_workouts_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const Color cleverBlue = Color(0xFF1E5AA8);
  static const Color fitGreen = Color(0xFF7BC043);
 @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showLogo = false;
  @override
void initState() {
  super.initState();

  Future.delayed(const Duration(milliseconds: 150), () {
    setState(() => _showLogo = true);
  });
}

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
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white,
                  Colors.white,
                  Color(0xFF1E5AA8),
                  Color(0xFF7BC043),
                ],
                stops: [0.0, 0.10, 0.7, 1.0],
              ),
            ),
            child: Row(
              children: [
                // IMAGEN LATERAL (DESKTOP)
                if (isDesktop)
                  Expanded(
                    flex: 6,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 40),
                      child: AnimatedSlide(
  offset: _showLogo ? Offset.zero : const Offset(0, -0.25),
  duration: const Duration(milliseconds: 700),
  curve: Curves.easeOut,
  child: AnimatedOpacity(
    opacity: _showLogo ? 1 : 0,
    duration: const Duration(milliseconds: 700),
    child: Image.asset(
      'assets/images/logo.png',
      height: MediaQuery.of(context).size.height * 0.35,
    ),
  ),
),
                    ),
                  ),

                // CONTENIDO PRINCIPAL
                Expanded(
                  flex: 5,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height,
                        child: Stack(
                          children: [
                            // LOGO
                            Positioned(
                              top: 80,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: Image.asset(
                                  'assets/images/logo.png',
                                  height: MediaQuery.of(context).size.height * 0.35,
                                ),
                              ),
                            ),

                            // CONTENIDO
                            Positioned(
                              top: 350,
                              left: 24,
                              right: 24,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Bienvenido 👋',
                                    style: GoogleFonts.poppins(
                                      fontSize: isDesktop ? 35 : 28,
                                      fontWeight: FontWeight.w800,
                                      color: HomeScreen.cleverBlue,
                                    ),
                                  ),

                                  const SizedBox(height: 30),

                                  Text(
                                    user?.email ?? '',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 16,
                                      color: Colors.white,
                                    ),
                                  ),

                                  const SizedBox(height: 60),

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

                                  const SizedBox(height: 36),

                                  TextButton.icon(
                                    onPressed: () => _logout(context),
                                    icon: const Icon(
                                      Icons.logout,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                    label: Text(
                                      'Cerrar sesión',
                                      style: GoogleFonts.montserrat(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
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

// ======================================================
// BOTÓN HOME (ÚNICO)
// ======================================================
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
                  color: HomeScreen.cleverBlue,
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
