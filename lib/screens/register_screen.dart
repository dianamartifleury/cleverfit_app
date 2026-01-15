import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cleverfit_app/widgets/custom_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  static const Color cleverBlue = Color(0xFF1E5AA8);
  static const Color fitGreen = Color(0xFF7BC043);

  // Controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _loading = false;
  String? _error;

  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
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
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // =========================
  // REGISTER
  // =========================
 Future<void> _register() async {
  if (_passwordController.text.trim() !=
      _confirmPasswordController.text.trim()) {
    setState(() => _error = 'Las contraseñas no coinciden');
    return;
  }

  setState(() {
    _loading = true;
    _error = null;
  });

  try {
    final credential =
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    await FirebaseFirestore.instance
        .collection('users')
        .doc(credential.user!.uid)
        .set({
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'createdAt': Timestamp.now(),
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ Cuenta creada correctamente'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pop(context);
  } catch (e) {
    debugPrint('REGISTER ERROR: $e');

    String message = 'Error al crear la cuenta';

    if (e is FirebaseAuthException) {
      message = 'Auth: ${e.code}';
    } else if (e is FirebaseException) {
      message = e.message ?? message;
    }

    setState(() => _error = message);
  } finally {
    setState(() => _loading = false);
  }
}

  // =========================
  // UI
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final isDesktop = width >= 900;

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
                        'assets/images/login_male.png',
                        fit: BoxFit.fitHeight,
                        height: MediaQuery.of(context).size.height,
                      ),
                    ),
                  ),

                Expanded(
                  flex: 5,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: FadeTransition(
                        opacity: _fade,
                        child: SlideTransition(
                          position: _slide,
                          child: ConstrainedBox(
                            constraints:
                                const BoxConstraints(maxWidth: 420),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  'assets/images/logo.png',
                                  height: isDesktop ? 220 : 160,
                                ),
                                const SizedBox(height: 16),

                                Text(
                                  'CREA TU CUENTA',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    fontSize: isDesktop ? 36 : 30,
                                    fontWeight: FontWeight.w800,
                                    color: cleverBlue,
                                  ),
                                ),
                                const SizedBox(height: 32),

                                CustomTextField(
                                  label: 'Nombre',
                                  controller: _nameController,
                                ),
                                const SizedBox(height: 16),

                                CustomTextField(
                                  label: 'Email',
                                  controller: _emailController,
                                ),
                                const SizedBox(height: 16),

                                CustomTextField(
                                  label: 'Contraseña',
                                  obscure: true,
                                  controller: _passwordController,
                                ),
                                const SizedBox(height: 16),

                                CustomTextField(
                                  label: 'Confirmar contraseña',
                                  obscure: true,
                                  controller:
                                      _confirmPasswordController,
                                ),
                                const SizedBox(height: 24),

                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed:
                                        _loading ? null : _register,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: fitGreen,
                                      padding:
                                          const EdgeInsets.symmetric(
                                              vertical: 14),
                                      shape:
                                          RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(30),
                                      ),
                                    ),
                                    child: _loading
                                        ? const CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          )
                                        : const Text('Crear cuenta'),
                                  ),
                                ),

                                if (_error != null) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    _error!,
                                    style: const TextStyle(
                                        color: Colors.red),
                                    textAlign: TextAlign.center,
                                  ),
                                ],

                                const SizedBox(height: 12),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context),
                                  child:
                                      const Text('Ya tengo cuenta'),
                                ),
                              ],
                            ),
                          ),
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
