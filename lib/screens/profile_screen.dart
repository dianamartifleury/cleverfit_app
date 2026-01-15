import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/cleverfit_header.dart';
import 'create_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const Color cleverBlue = Color(0xFF1E5AA8);
  static const Color fitGreen = Color(0xFF7BC043);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      body: Stack(
        children: [
          // =========================
          // FONDO GRADIENTE FULLSCREEN
          // =========================
          Container(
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
                stops: [
                  0.0,
                  0.10,
                  0.70,
                  1.0,
                ],
              ),
            ),
          ),

          // =========================
          // HEADER REUTILIZABLE
          // =========================
          const CleverFitHeader(showBack: true),

          // =========================
          // CONTENIDO
          // =========================
          Padding(
            padding: const EdgeInsets.only(top: 130),
            child: user == null
                ? const Center(
                    child: Text(
                      'Usuario no autenticado',
                      style: TextStyle(color: Colors.white),
                    ),
                  )
                : StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: cleverBlue,
                          ),
                        );
                      }

                      if (!snapshot.hasData ||
                          !snapshot.data!.exists) {
                        return _NoProfileView();
                      }

                      final data =
                          snapshot.data!.data() as Map<String, dynamic>;

                      return _ProfileView(
                        data: data,
                        context: context,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // =========================
  // PERFIL EXISTENTE
  // =========================
  Widget _ProfileView({
    required Map<String, dynamic> data,
    required BuildContext context,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 24),

          CircleAvatar(
            radius: 54,
            backgroundColor: Colors.white,
            child: Icon(Icons.person, size: 64, color: cleverBlue),
          ),

          const SizedBox(height: 16),

          Text(
            data['name'] ?? '',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          Text(
            'Objetivo: ${data['goal']}',
            style: GoogleFonts.montserrat(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),

          const SizedBox(height: 32),

          _infoCard('Edad', '${data['age']} años'),
          _infoCard('Altura', '${data['height']} cm'),
          _infoCard('Peso', '${data['weight']} kg'),
          _infoCard('Actividad', data['activityLevel']),
          _infoCard('Objetivo',data['goal']),
          _infoCard('Calorías diarias', '${data['calories']} kcal'),

          const SizedBox(height: 24),

          OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CreateProfileScreen(),
                ),
              );
            },
            icon: const Icon(Icons.edit, color: Colors.white),
            label: const Text('Editar perfil'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // NO HAY PERFIL
  // =========================
  Widget _NoProfileView() {
    return const Center(
      child: Text(
        'Aún no has creado tu perfil',
        style: TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _infoCard(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.bold,
              color: cleverBlue,
            ),
          ),
        ],
      ),
    );
  }
}
