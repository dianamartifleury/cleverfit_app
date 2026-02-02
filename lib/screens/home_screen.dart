import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'my_menus_screen.dart';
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
  // =========================
  // ESTADOS DE ANIMACIÓN
  // =========================
  bool _showLogo = false;
  bool _showWelcome = false;
  bool _showBtn1 = false;
  bool _showBtn2 = false;
  bool _showBtn3 = false;

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 200),
        () => setState(() => _showLogo = true));
    Future.delayed(const Duration(milliseconds: 700),
        () => setState(() => _showWelcome = true));
    Future.delayed(const Duration(milliseconds: 1100),
        () => setState(() => _showBtn1 = true));
    Future.delayed(const Duration(milliseconds: 1300),
        () => setState(() => _showBtn2 = true));
    Future.delayed(const Duration(milliseconds: 1500),
        () => setState(() => _showBtn3 = true));
  }

  // =========================
  // TRANSICIÓN ENTRE PANTALLAS
  // =========================
  void _pushWithTransition(BuildContext context, Widget page) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, animation, __, child) {
          final slide = Tween(
            begin: const Offset(0.08, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          ));

          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: slide, child: child),
          );
        },
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      body: Container(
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
            if (isDesktop)
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.only(left: 40),
                  child: Image.asset(
                    'assets/images/login_female.png',
                    fit: BoxFit.fitHeight,
                  ),
                ),
              ),

            Expanded(
              flex: 5,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Stack(
                    children: [
                      // =========================
                      // LOGO
                      // =========================
                      Positioned(
                        top: 80,
                        left: 0,
                        right: 0,
                        child: AnimatedSlide(
                          offset: _showLogo
                              ? Offset.zero
                              : const Offset(0, -0.25),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOut,
                          child: AnimatedOpacity(
                            opacity: _showLogo ? 1 : 0,
                            duration: const Duration(milliseconds: 600),
                            child: Image.asset(
                              'assets/images/logo.png',
                              height:
                                  MediaQuery.of(context).size.height * 0.30,
                            ),
                          ),
                        ),
                      ),

                      // =========================
                      // CONTENIDO
                      // =========================
                      Positioned(
                        top: 350,
                        left: 24,
                        right: 24,
                        child: Column(
                          children: [
                            AnimatedOpacity(
                              opacity: _showWelcome ? 1 : 0,
                              duration: const Duration(milliseconds: 500),
                              child: Text(
                                'Bienvenido 👋',
                                style: GoogleFonts.poppins(
                                  fontSize: isDesktop ? 34 : 28,
                                  fontWeight: FontWeight.w800,
                                  color: HomeScreen.cleverBlue,
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            Text(
                              user?.email ?? '',
                              style: GoogleFonts.montserrat(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),

                            const SizedBox(height: 48),

                            _animatedButton(
                              _showBtn1,
                              HomeLink(
                                text: 'Mi perfil',
                                icon: Icons.person,
                                onTap: () => _pushWithTransition(
                                  context,
                                  const ProfileScreen(),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            _animatedButton(
                              _showBtn2,
                              HomeLink(
                                text: 'Mi dieta personalizada',
                                icon: Icons.restaurant,
                                onTap: () => _pushWithTransition(
                                  context,
                                  const PersonalizedDietScreen(),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            _animatedButton(
                              _showBtn3,
                              HomeLink(
                                text: 'Mis rutinas',
                                icon: Icons.fitness_center,
                                onTap: () => _pushWithTransition(
                                  context,
                                  const MyWorkoutsScreen(),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            _animatedButton(
                              _showBtn3,
                              HomeLink(
                                text: 'Mis menús',
                                icon: Icons.restaurant_menu,
                                onTap: () => _pushWithTransition(
                                  context,
                                  const MyMenusScreen(),
                                ),
                              ),
                            ),

                            const SizedBox(height: 36),

                            TextButton.icon(
                              onPressed: () => _logout(context),
                              icon: const Icon(Icons.logout,
                                  color: Colors.white),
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
          ],
        ),
      ),
    );
  }

  Widget _animatedButton(bool show, Widget child) {
    return AnimatedSlide(
      offset: show ? Offset.zero : const Offset(0, 0.15),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        opacity: show ? 1 : 0,
        duration: const Duration(milliseconds: 400),
        child: child,
      ),
    );
  }
}

// ======================================================
// BOTÓN HOME (HOVER + TAP)
// ======================================================
class HomeLink extends StatefulWidget {
  final String text;
  final IconData icon;
  final VoidCallback onTap;

  const HomeLink({
    super.key,
    required this.text,
    required this.icon,
    required this.onTap,
  });

  @override
  State<HomeLink> createState() => _HomeLinkState();
}

class _HomeLinkState extends State<HomeLink> {
  bool _active = false;

  void _set(bool v) => setState(() => _active = v);

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _set(true),   // 🖱 desktop / web
      onExit: (_) => _set(false),
      child: GestureDetector(
        onTapDown: (_) => _set(true), // 📱 móvil
        onTapCancel: () => _set(false),
        onTapUp: (_) {
          _set(false);
          widget.onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding:
              const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_active ? 0.15 : 0.08),
                blurRadius: _active ? 14 : 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(widget.icon, color: HomeScreen.fitGreen),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  widget.text,
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _active
                        ? HomeScreen.fitGreen
                        : HomeScreen.cleverBlue,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
