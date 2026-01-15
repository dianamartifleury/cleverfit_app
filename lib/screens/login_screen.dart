import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:cleverfit_app/widgets/custom_text_field.dart';
import 'package:cleverfit_app/screens/register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  static const Color cleverBlue = Color(0xFF1E5AA8);
  static const Color fitGreen = Color(0xFF7BC043);

  // Controllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _loading = false;
  String? _error;

  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _logoScale;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _logoScale = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // 🔐 LOGIN (SIN NAVEGACIÓN)
  Future<void> _login() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      // ❌ NO Navigator aquí
      // ✅ AuthGate se encarga
    } on FirebaseAuthException catch (e) {
      setState(() {
        _error = e.message ?? 'Error al iniciar sesión';
      });
    } catch (_) {
      setState(() {
        _error = 'Error inesperado';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  // =========================
  // BUILD
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;

          if (width >= 1200) {
            return _desktopLayout(context, logoScale: 2.0);
          } else if (width >= 900) {
            return _desktopLayout(context, logoScale: 1.6);
          } else {
            return _mobileLayout(context);
          }
        },
      ),
    );
  }

  // =========================
  // DESKTOP / TABLET
  // =========================
  Widget _desktopLayout(BuildContext context, {required double logoScale}) {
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
                constraints: const BoxConstraints(maxWidth: 420),
                child: _animatedForm(
                  context,
                  isMobile: false,
                  logoScale: logoScale,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // MOBILE
  // =========================
  Widget _mobileLayout(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _logoScale,
                child: Image.asset(
                  'assets/images/logo.png',
                  height: 220,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0.5,
                      child: Image.asset(
                        'assets/images/login_female.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: _animatedForm(
                      context,
                      isMobile: true,
                      logoScale: 1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // FORMULARIO
  // =========================
  Widget _animatedForm(
    BuildContext context, {
    required bool isMobile,
    required double logoScale,
  }) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: _form(
          context,
          isMobile: isMobile,
          logoScale: logoScale,
        ),
      ),
    );
  }

  Widget _form(
    BuildContext context, {
    required bool isMobile,
    required double logoScale,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!isMobile)
          FadeTransition(
            opacity: _fade,
            child: ScaleTransition(
              scale: _logoScale,
              child: Transform.scale(
                scale: logoScale,
                child: Image.asset(
                  'assets/images/logo.png',
                  height: 360,
                ),
              ),
            ),
          ),

        Text(
          'ENTRENA CON INTELIGENCIA',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: isMobile ? 32 : 48,
            fontWeight: FontWeight.w800,
            color: cleverBlue,
          ),
        ),

        const SizedBox(height: 32),

        CustomTextField(
          label: 'Email',
          controller: _emailController,
          filled: isMobile,
          fillColor: isMobile ? Colors.white.withOpacity(0.9) : null,
        ),
        const SizedBox(height: 16),

        CustomTextField(
          label: 'Contraseña',
          obscure: true,
          controller: _passwordController,
          filled: isMobile,
          fillColor: isMobile ? Colors.white.withOpacity(0.9) : null,
        ),

        const SizedBox(height: 24),

        SizedBox(
          width: isMobile ? double.infinity : null,
          child: ElevatedButton(
            onPressed: _loading ? null : _login,
            style: ElevatedButton.styleFrom(
              backgroundColor: fitGreen,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: _loading
                ? const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  )
                : Text(
                    'Iniciar sesión',
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: cleverBlue,
                    ),
                  ),
          ),
        ),

        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
        ],

        const SizedBox(height: 12),

        TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const RegisterScreen(),
              ),
            );
          },
          child: Text(
            'Crear cuenta',
            style: GoogleFonts.montserrat(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: cleverBlue,
            ),
          ),
        ),
      ],
    );
  }
}

