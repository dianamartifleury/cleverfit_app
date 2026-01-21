import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'weekly_menu_screen.dart';
import '../theme/cleverfit_theme.dart';
import '../widgets/cleverfit_header.dart';
import 'create_profile_screen.dart';

class PersonalizedDietScreen extends StatefulWidget {
  const PersonalizedDietScreen({super.key});

  @override
  State<PersonalizedDietScreen> createState() =>
      _PersonalizedDietScreenState();
}

class _PersonalizedDietScreenState extends State<PersonalizedDietScreen> {
  final List<String> _intolerances = [];
  String _dietType = 'none';

  final TextEditingController _excludedFoodsController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      body: Stack(
        children: [
          _background(),
          CleverFitHeader(showBack: true),

          Padding(
            padding: const EdgeInsets.only(top: 180),
            child: user == null
                ? _centerText('Usuario no autenticado')
                : StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid)
                        .snapshots(),
                    builder: (context, profileSnapshot) {
                      if (!profileSnapshot.hasData) return _loader();

                      if (!profileSnapshot.data!.exists) {
                        return _noProfileView(context);
                      }

                      final profile = profileSnapshot.data!.data()
                          as Map<String, dynamic>;

                      return FutureBuilder<DocumentSnapshot>(
                        future: FirebaseFirestore.instance
                            .collection('diet_preferences')
                            .doc(user.uid)
                            .get(),
                        builder: (context, prefSnapshot) {
                          if (!prefSnapshot.hasData) return _loader();

                          if (!prefSnapshot.data!.exists) {
                            return _preferencesForm(context, profile);
                          }

                          final prefs = prefSnapshot.data!.data()
                              as Map<String, dynamic>;

                          return _summaryView(context, profile, prefs);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // =========================
  // VISTAS
  // =========================

  Widget _noProfileView(BuildContext context) {
    return _centered(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _title(context, 'Aún no has creado tu perfil'),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CreateProfileScreen(),
              ),
            ),
            child: const Text('Crear mi perfil'),
          ),
        ],
      ),
    );
  }

  Widget _preferencesForm(
      BuildContext context, Map<String, dynamic> profile) {
    return _centered(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(context, 'Hola ${profile['name']} 👋'),
          _paragraph(context, 'Objetivo: ${profile['goal']}'),
          _paragraph(
            context,
            'Calorías: ${profile['calories']} kcal',
          ),

          const SizedBox(height: 24),
          _section(context, 'Intolerancias'),
          _checkbox(context, 'Lactosa', 'lactosa'),
          _checkbox(context, 'Gluten', 'gluten'),
          _checkbox(context, 'Frutos secos', 'frutos_secos'),
          _checkbox(context, 'Huevo', 'huevo'),

          const SizedBox(height: 24),
          _section(context, 'Tipo de dieta'),
          _radio(context, 'Ninguna', 'none'),
          _radio(context, 'Vegetariana', 'vegetarian'),
          _radio(context, 'Vegana', 'vegan'),
          _radio(context, 'Keto', 'keto'),

          const SizedBox(height: 24),
          _section(context, 'Alimentos excluidos'),
          _textField(
            context,
            _excludedFoodsController,
            'Ej: pescado, brócoli',
          ),

          const SizedBox(height: 32),
          Center(
            child: ElevatedButton(
              onPressed: _savePreferences,
              child: const Text('Guardar preferencias'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryView(
    BuildContext context,
    Map<String, dynamic> profile,
    Map<String, dynamic> prefs,
  ) {
    return _centered(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(context, 'Mi dieta personalizada'),
          _paragraph(context, 'Objetivo: ${profile['goal']}'),
          _paragraph(
            context,
            'Calorías: ${profile['calories']} kcal',
          ),
          _paragraph(context, 'Dieta: ${prefs['dietType']}'),

          const SizedBox(height: 32),

          Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const WeeklyMenuScreen(),
                  ),
                );
              },
              child: const Text('Ver mi menú semanal'),
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // HELPERS
  // =========================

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

  Widget _centered(Widget child) => SingleChildScrollView(
        child: Center(
          child: Container(
            width: 520,
            padding: const EdgeInsets.all(20),
            child: child,
          ),
        ),
      );

  Widget _title(BuildContext context, String text) =>
      Text(text, style: Theme.of(context).textTheme.headlineLarge);

  Widget _section(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 6),
        child: Text(
          text,
          style: Theme.of(context)
              .textTheme
              .headlineMedium!
              .copyWith(color: Colors.black),
        ),
      );

  Widget _paragraph(BuildContext context, String text) =>
      Text(text, style: Theme.of(context).textTheme.bodyLarge);

  Widget _checkbox(BuildContext context, String label, String value) {
    final isChecked = _intolerances.contains(value);

    return CheckboxListTile(
      value: isChecked,
      onChanged: (v) => setState(() =>
          v! ? _intolerances.add(value) : _intolerances.remove(value)),
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? CleverFitTheme.fitGreen
            : Colors.white,
      ),
      checkColor: Colors.white,
      side: BorderSide(color: CleverFitTheme.fitGreen),
      title:
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
      dense: true,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _radio(BuildContext context, String label, String value) {
    return RadioListTile<String>(
      value: value,
      groupValue: _dietType,
      onChanged: (v) => setState(() => _dietType = v!),
      activeColor: CleverFitTheme.fitGreen,
      title:
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
      dense: true,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _textField(
    BuildContext context,
    TextEditingController controller,
    String hint,
  ) =>
      TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      );

  Widget _loader() =>
      const Center(child: CircularProgressIndicator());

  Widget _centerText(String text) =>
      Center(child: Text(text));

  Future<void> _savePreferences() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    await FirebaseFirestore.instance
        .collection('diet_preferences')
        .doc(uid)
        .set({
      'intolerances': _intolerances,
      'dietType': _dietType,
      'excludedFoods': _excludedFoodsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
