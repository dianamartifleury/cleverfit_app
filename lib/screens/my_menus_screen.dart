import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../theme/cleverfit_theme.dart';
import '../widgets/cleverfit_header.dart';
import 'weekly_menu_screen.dart';

class MyMenusScreen extends StatelessWidget {
  const MyMenusScreen({super.key});


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _background(),

          CleverFitHeader(showBack: true),

          Padding(
            padding: const EdgeInsets.only(top: 140),
            child: Column(
              children: [
                Text(
                  'Mis menús',
                  style: GoogleFonts.montserrat(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 20),

                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
        .collection('users')
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .collection('saved_menus')
        .orderBy('createdAt', descending: true)
        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      if (!snapshot.hasData ||
                          snapshot.data!.docs.isEmpty) {
                        return _emptyState();
                      }

                      return ListView(
                        padding: const EdgeInsets.all(20),
                        children: snapshot.data!.docs.map((doc) {
                          final data =
                              doc.data() as Map<String, dynamic>;

                          return _menuCard(
                            context,
                            title: data['title'] ?? 'Menú',
                                createdAt:
                                (data['createdAt'] as Timestamp).toDate(),
                           menu: Map<String, dynamic>.from(data['menu']),
                          description: data['description'] ?? '',
                            icon: data['icon'] ?? '🍽',
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // UI COMPONENTS
  // =========================

Widget _menuCard(
  BuildContext context, {
  required String title,
  required String description,
  required String icon,
  required DateTime createdAt,
  required Map<String, dynamic> menu,
}) {
  return Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.06),
          blurRadius: 12,
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // ─────────────────────────────
        // ICONO + TÍTULO + DESCRIPCIÓN
        // ─────────────────────────────
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              icon,
              style: const TextStyle(fontSize: 30),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: CleverFitTheme.cleverBlue,
                    ),
                  ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // ───────── FECHA ─────────
        Text(
          'Guardado el ${_formatDate(createdAt)}',
          style: const TextStyle(
            fontSize: 13,
            color: Colors.black54,
          ),
        ),

        const SizedBox(height: 16),

        // ───────── BOTÓN ─────────
        Align(
          alignment: Alignment.centerRight,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.restaurant_menu),
            label: const Text('Ver menú'),
            style: ElevatedButton.styleFrom(
              backgroundColor: CleverFitTheme.fitGreen,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const WeeklyMenuScreen(),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.bookmark_border, size: 64, color: Colors.white70),
          SizedBox(height: 16),
          Text(
            'Aún no has guardado menús',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // HELPERS
  // =========================

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _background() => Container(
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
            stops: [0, 0.15, 0.7, 1],
          ),
        ),
      );
}
