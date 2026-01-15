import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../widgets/cleverfit_header.dart';

class CreateProfileScreen extends StatefulWidget {
  final Map<String, dynamic>? existingData;

  const CreateProfileScreen({super.key, this.existingData});

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  static const Color cleverBlue = Color(0xFF1E5AA8);
  static const Color fitGreen = Color(0xFF7BC043);

  final _nameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  DateTime? _birthDate;
  String _gender = 'Mujer';
  String _goal = 'Perder grasa';
  String _activity = 'Actividad ligera';

  int? _recommendedCalories;
  bool _saving = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();

    if (widget.existingData != null) {
      _loadData(widget.existingData!);
      _isEditing = true;
    } else {
      _loadFromFirestore();
    }
  }

  Future<void> _loadFromFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (!doc.exists) return;

    _loadData(doc.data()!);
    setState(() => _isEditing = true);
  }

  void _loadData(Map<String, dynamic> d) {
    _nameController.text = d['name'] ?? '';
    _lastNameController.text = d['lastName'] ?? '';
    _heightController.text = d['height']?.toString() ?? '';
    _weightController.text = d['weight']?.toString() ?? '';
    _gender = d['gender'] ?? _gender;
    _goal = d['goal'] ?? _goal;
    _activity = d['activityLevel'] ?? _activity;
    _recommendedCalories = d['calories'];

    if (d['birthDate'] != null) {
      _birthDate = (d['birthDate'] as Timestamp).toDate();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // FONDO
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
                stops: [0.0, 0.10, 0.70, 1.0],
              ),
            ),
          ),

          // ✅ HEADER CORREGIDO (NO BLOQUEA TOQUES)
         const Positioned(
  top: 0,
  left: 0,
  right: 0,
  // 🔥 ALTURA REAL DEL HEADER
  child: CleverFitHeader(showBack: true),
),

          // CONTENIDO
          Padding(
            padding: const EdgeInsets.only(top: 130),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        _isEditing ? 'EDITAR PERFIL' : 'CREA TU PERFIL',
                        style: GoogleFonts.poppins(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: cleverBlue,
                        ),
                      ),

                      const SizedBox(height: 15),

                      _card(_input('Nombre', _nameController)),
                      _card(_input('Apellidos (opcional)', _lastNameController)),
                      _card(_dropdown(
                        label: 'Sexo',
                        value: _gender,
                        items: const ['Mujer', 'Hombre'],
                        onChanged: (v) => setState(() => _gender = v!),
                      )),
                      _card(_datePicker()),
                      _card(_input(
                        'Altura (cm)',
                        _heightController,
                        keyboard: TextInputType.number,
                      )),
                      _card(_input(
                        'Peso (kg)',
                        _weightController,
                        keyboard: TextInputType.number,
                      )),
                      _card(_dropdown(
                        label: 'Nivel de actividad',
                        value: _activity,
                        items: const [
                          'Sedentaria',
                          'Actividad ligera',
                          'Actividad moderada',
                          'Muy activa',
                        ],
                        onChanged: (v) => setState(() => _activity = v!),
                      )),
                      _card(_dropdown(
                        label: 'Objetivo',
                        value: _goal,
                        items: const [
                          'Perder grasa',
                          'Mantenimiento',
                          'Ganar masa muscular',
                        ],
                        onChanged: (v) => setState(() => _goal = v!),
                      )),

                      const SizedBox(height: 12),

                      ElevatedButton(
                        onPressed: _saving ? null : _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cleverBlue,
                          padding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 40),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: Text(
                          _isEditing ? 'Guardar cambios' : 'Guardar perfil',
                          style: GoogleFonts.montserrat(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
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
  }

  Widget _card(Widget child) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 6,
          ),
        ],
      ),
      child: child,
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      isDense: true,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      contentPadding:
          const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
    );
  }

  Widget _input(String label, TextEditingController controller,
      {TextInputType keyboard = TextInputType.text}) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      style: const TextStyle(fontSize: 13),
      decoration: _decoration(label),
    );
  }

  Widget _dropdown({
    required String label,
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
    value: value,
    isExpanded: true,

    icon: const Icon(Icons.keyboard_arrow_down_rounded),

    itemHeight: 100, // 🔥 BAJA el texto dentro del campo

    style: const TextStyle(fontSize: 13, color: Colors.black, ),

    items: items
        .map(
          (e) => DropdownMenuItem<String>(
            value: e,
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(top: 6), // ajuste fino
              child: Text(e),
            ),
          ),
        )
        .toList(),


    onChanged: onChanged,

    // 🔥 ESTÉTICA DEL CAMPO (YA LA TENÍAS BIEN)
    decoration: _decoration(label).copyWith(
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

  Widget _datePicker() {
    final dateText = _birthDate == null
        ? 'Seleccionar fecha'
        : '${_birthDate!.day}/${_birthDate!.month}/${_birthDate!.year}';

    return InkWell(
      onTap: _pickBirthDate,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Fecha de nacimiento',
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          dateText,
          style: const TextStyle(fontSize: 13),
        ),
      ),
    );
  }

  Future<void> _pickBirthDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(1990),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      setState(() => _birthDate = date);
    }
  }

  Future<void> _saveProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({
      'name': _nameController.text.trim(),
      'lastName': _lastNameController.text.trim(),
      'gender': _gender,
      'birthDate': Timestamp.fromDate(_birthDate!),
      'height': double.parse(_heightController.text),
      'weight': double.parse(_weightController.text),
      'activityLevel': _activity,
      'goal': _goal,
      'calories': _recommendedCalories,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (!mounted) return;
    Navigator.pop(context);
  }
}
