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
  bool _editingPreferences = false;

    // 🆕 paso actual del formulario
  int _currentStep = 0;

  final TextEditingController _excludedFoodsController =
      TextEditingController();
  final TextEditingController _preferredFoodsController =
      TextEditingController();
        // 🆕 número total de pasos
  int get _totalSteps => 4;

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

                          if (!prefSnapshot.data!.exists ||
                              _editingPreferences) {
                            return _animated(
                              key: const ValueKey('form'),
                              child: _preferencesForm(context, profile),
                            );
                          }

                          final prefs = prefSnapshot.data!.data()
                              as Map<String, dynamic>;

                          return _animated(
                            key: const ValueKey('summary'),
                            child: _summaryView(context, profile, prefs),
                          );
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
  // ANIMACIÓN (FIX CRÍTICO)
  // =========================
  Widget _animated({required Widget child, required Key key}) {
    return _centered(
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: KeyedSubtree(
          key: key,
          child: child,
        ),
      ),
    );
  }

  // =========================
  // VISTAS
  // =========================

  Widget _noProfileView(BuildContext context) {
    return _centered(
      Column(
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
  BuildContext context,
  Map<String, dynamic> profile,
) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _title(context, 'Personaliza tu dieta 🧠'),
      _progressBar((_currentStep + 1) / _totalSteps),
      const SizedBox(height: 24),
    Text(
  'Paso ${_currentStep + 1} de $_totalSteps',
  style: TextStyle(
    color: Colors.white.withOpacity(0.85),
    fontSize: 14,
    fontWeight: FontWeight.w500,
  ),
),

      GestureDetector(
  onHorizontalDragEnd: (details) {
    if (details.primaryVelocity == null) return;

    // 👉 swipe derecha (volver)
    if (details.primaryVelocity! > 0 && _currentStep > 0) {
      setState(() => _currentStep--);
    }

    // 👉 swipe izquierda (avanzar)
    if (details.primaryVelocity! < 0 &&
        _currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
    }
  },
  child: AnimatedSwitcher(
    duration: const Duration(milliseconds: 350),
    transitionBuilder: (child, animation) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.1, 0),
          end: Offset.zero,
        ).animate(animation),
        child: FadeTransition(
          opacity: animation,
          child: child,
        ),
      );
    },
    child: _stepContent(context),
  ),
),

      const SizedBox(height: 32),

      _stepControls(),
    ],
  );
}

  Widget _stepContent(BuildContext context) {
  switch (_currentStep) {
    case 0:
      return AnimatedContainer(
  duration: const Duration(milliseconds: 250),
  curve: Curves.easeOut,
  child: KeyedSubtree(
        key: const ValueKey(0),
        child: _infoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _section(context, 'Intolerancias'),
            _checkbox('Lactosa', 'lactosa'),
            _checkbox('Gluten', 'gluten'),
            _checkbox('Frutos secos', 'frutos_secos'),
            _checkbox('Huevo', 'huevo'),
          ],
        ),
        ),
  ),
      );
  case 1:
    return AnimatedContainer(
  duration: const Duration(milliseconds: 250),
  curve: Curves.easeOut,
  child: KeyedSubtree(
  key: const ValueKey(1),
  child: _infoCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _section(context, 'Tipo de dieta'),
        _radio('Ninguna', 'none'),
        _radio('Vegetariana', 'vegetarian'),
        _radio('Vegana', 'vegan'),
        _radio('Keto', 'keto'),
      ],
    ),
  ),
  ),
);


    case 2:
      return AnimatedContainer(
  duration: const Duration(milliseconds: 250),
  curve: Curves.easeOut,
  child:  KeyedSubtree(
        key: const ValueKey(2),
        child: _infoCard(
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _section(context, 'Alimentos que prefieres evitar'),
            _textField(
              _excludedFoodsController,
              'Ej: brócoli, hígado, espinacas',
            ),
          ],
        ),
      ),
    ),
      );

    case 3:
      return AnimatedContainer(
  duration: const Duration(milliseconds: 250),
  curve: Curves.easeOut,
  child:  KeyedSubtree(
        key: const ValueKey(3),
        child:_infoCard(
         child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _section(context, 'Alimentos que te gustaría incluir'),
            _textField(
              _preferredFoodsController,
              'Ej: aguacate, salmón, arroz',
            ),
          ],
        ),
        ),
      ),
    );;

    default:
      return const SizedBox.shrink();
  }
}
Widget _stepControls() {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      if (_currentStep > 0)
        TextButton(
          onPressed: () =>setState(() => _currentStep--),
           style: TextButton.styleFrom(
    foregroundColor: Colors.white, // 👈 TEXTO BLANCO
    textStyle: const TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    ),
  ),
          child: const Text('Anterior'),
        )
      else
        const SizedBox(width: 80),

      AnimatedScale(
  scale: 1,
  duration: const Duration(milliseconds: 200),
  child: ElevatedButton(
    onPressed: () {
      if (_currentStep < _totalSteps - 1) {
        setState(() => _currentStep++);
      } else {
        _savePreferences();
      }
    },
    child: AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Text(
        _currentStep == _totalSteps - 1
            ? 'Guardar preferencias'
            : 'Siguiente',
        key: ValueKey(_currentStep),
      ),
    ),
  ),
),
    ],
  );
}

  Widget _summaryView(
    BuildContext context,
    Map<String, dynamic> profile,
    Map<String, dynamic> prefs,
  ) {
    return Column(
      children: [
        _title(context, 'Tu dieta está lista para ti 🎉'),
        _progressBar(1),
        const SizedBox(height: 20),

        _infoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _infoRow(Icons.flag, 'Objetivo', profile['goal']),
              _infoRow(Icons.local_fire_department, 'Calorías',
                  '${profile['calories']} kcal'),
              _infoRow(Icons.restaurant, 'Dieta', prefs['dietType']),
              _infoList(Icons.block, 'Alimentos excluidos',
                  prefs['excludedFoods']),
              _infoList(Icons.favorite, 'Alimentos preferidos',
                  prefs['preferredFoods']),
            ],
          ),
        ),

        const SizedBox(height: 20),

        _infoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                '🍽 Ejemplo de tu menú',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(label: Text('🍓 Avena + fruta')),
                  Chip(label: Text('🥗 Quinoa + verduras')),
                  Chip(label: Text('🍲 Crema + proteína')),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 32),

        ElevatedButton.icon(
          icon: const Icon(Icons.calendar_month),
          label: const Text('Ver mi menú semanal'),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const WeeklyMenuScreen(),
            ),
          ),
        ),

        const SizedBox(height: 12),

        TextButton(
          onPressed: () => setState(() => _editingPreferences = true),
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
          ),
          child: const Text('Editar preferencias'),
        ),
      ],
    );
  }

  // =========================
  // FEEDBACK GUARDADO ✓
  // =========================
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
      'preferredFoods': _preferredFoodsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Preferencias guardadas'),
          duration: Duration(seconds: 2),
        ),
      );
    }

    setState(() => _editingPreferences = false);
  }

  // =========================
  // HELPERS (SIN CAMBIOS)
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

  Widget _progressBar(double value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: value,
            backgroundColor: Colors.grey.shade300,
            color: CleverFitTheme.fitGreen,
            minHeight: 10,
          ),
        ),
      );

  Widget _infoCard({required Widget child}) => Container(
        padding: const EdgeInsets.all(24),
         constraints: const BoxConstraints(minHeight: 220),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
            ),
          ],
        ),
        child: child,
      );

  Widget _infoRow(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: CleverFitTheme.fitGreen, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87)),
                  const SizedBox(height: 4),
                  Text(value,
                      style: const TextStyle(
                          fontSize: 14, color: Colors.black54)),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _infoList(
      IconData icon, String label, List<dynamic>? items) {
    if (items == null || items.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: CleverFitTheme.fitGreen, size: 20),
              const SizedBox(width: 8),
              Text(label,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.black)),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                items.map((e) => Chip(label: Text(e.toString()))).toList(),
          ),
        ],
      ),
    );
  }

  Widget _title(BuildContext context, String text) => Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context)
            .textTheme
            .headlineLarge!
            .copyWith(
              color: CleverFitTheme.cleverBlue,
              fontWeight: FontWeight.w800,
            ),
      );

  Widget _section(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: Theme.of(context)
              .textTheme
              .titleMedium!
              .copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
        ),
      );

  Widget _checkbox(String label, String value) {
    final isChecked = _intolerances.contains(value);

    return CheckboxListTile(
      value: isChecked,
      onChanged: (v) => setState(() =>
          v! ? _intolerances.add(value) : _intolerances.remove(value)),
      activeColor: CleverFitTheme.fitGreen,
      checkColor: Colors.white,
      title: Text(label, style: const TextStyle(color: Colors.black)),
      dense: true,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _radio(String label, String value) {
    return RadioListTile<String>(
      value: value,
      groupValue: _dietType,
      onChanged: (v) => setState(() => _dietType = v!),
      activeColor: CleverFitTheme.fitGreen,
      // ✅ FUERZA el borde cuando NO está seleccionado
    radioSide:  BorderSide(
      color: Color(0xFF7BC043), // mismo verde
      width: 2,
    ),

      title: Text(label, style: const TextStyle(color: Colors.black)),
      dense: true,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _textField(
    TextEditingController controller,
    String hint,
  ) =>
      TextField(
        controller: controller,
        style: const TextStyle(color: Colors.black),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.black54),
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
}
