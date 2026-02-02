import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../mocks/mock_weekly_menu.dart';
import '../theme/cleverfit_theme.dart';
import '../widgets/cleverfit_header.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'my_menus_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WeeklyMenuScreen extends StatefulWidget {
  const WeeklyMenuScreen({super.key});

  @override
  State<WeeklyMenuScreen> createState() => _WeeklyMenuScreenState();
}

class _WeeklyMenuScreenState extends State<WeeklyMenuScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> _days = const [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];

  final List<String> _dayKeys = const [
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
    'sunday',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _days.length, vsync: this);
  }
Future<void> _saveMenu() async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) return;

  await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('saved_menus')
      .add({
        'createdAt': Timestamp.now(),
        'title': 'Menú equilibrado semanal',
        'description': 'Alto en proteína y equilibrado en carbohidratos',
        'icon': '🥗',
        'menu': mockWeeklyMenu,
      });

  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('✅ Menú guardado')),
  );

  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const MyMenusScreen()),
  );
}




  @override
  Widget build(BuildContext context) {
    final macros = mockWeeklyMenu['macros'] as Map<String, dynamic>;
    final week = mockWeeklyMenu['week'] as Map<String, dynamic>;

    return Scaffold(
      body: Stack(
        children: [
          _background(),

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CleverFitHeader(showBack: true),
          ),

          Padding(
            padding: const EdgeInsets.only(top: 150),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _macrosCard(macros),
                ),

                const SizedBox(height: 30),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Center(
                    child: Text(
                      'Mi menú semanal',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

Center(
  child: ElevatedButton.icon(
    icon: const Icon(Icons.bookmark_add),
    label: const Text('Guardar menú'),
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: CleverFitTheme.cleverBlue,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
    ),
    onPressed: _saveMenu,
  ),
),

const SizedBox(height: 16),

                const SizedBox(height: 12),
                Padding(
  padding: const EdgeInsets.symmetric(horizontal: 5), // 👈 controla márgenes
                // ✅ TABBAR CORRECTO
                child:SizedBox(
                  width: double.infinity,
                  height: 48, // ⬅️ altura correcta para TabBar
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,

                    labelColor: CleverFitTheme.cleverBlue,
                    unselectedLabelColor: Colors.white,
                    indicatorColor: Colors.white,

                    labelStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 14,
                    ),
                  
                    labelPadding:
                        const EdgeInsets.symmetric(horizontal: 10),

                    tabs: _days.map((d) => Tab(text: d)).toList(),
                  ),
                ),
                ),

                const SizedBox(height: 12),

                // ✅ EXPANDED BIEN COLOCADO
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: _dayKeys.map((key) {
                      final day = week[key] as Map<String, dynamic>;
                      return _dayMenu(day);
                    }).toList(),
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
  // VISTA DE UN DÍA
  // =========================
  Widget _dayMenu(Map<String, dynamic> day) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _mealCard('🍳', 'Desayuno', day['breakfast']),
        _mealCard('🥗', 'Comida', day['lunch']),
        _mealCard('🍲', 'Cena', day['dinner']),
        _mealCard('🍎', 'Snack', day['snack']),
      ],
    );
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
            stops: [0.0, 0.15, 0.7, 1.0],
          ),
        ),
      );

  Widget _macrosCard(Map<String, dynamic> macros) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            CleverFitTheme.cleverBlue.withOpacity(0.9),
            CleverFitTheme.fitGreen.withOpacity(0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Macros diarios',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _macroRow('🔥', 'Calorías', '${macros['calories']} kcal'),
          _macroRow('💪', 'Proteína', '${macros['protein']} g'),
          _macroRow('🍞', 'Carbs', '${macros['carbs']} g'),
          _macroRow('🥑', 'Grasas', '${macros['fat']} g'),
        ],
      ),
    );
  }

  Widget _macroRow(String icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(icon),
          const SizedBox(width: 8),
          Expanded(
            child:
                Text(label, style: const TextStyle(color: Colors.white70)),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _mealCard(String icon, String title, dynamic meal) {
    final data = meal as Map<String, dynamic>;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: CleverFitTheme.cleverBlue,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  data['name'],
                  style: const TextStyle(
                    fontSize: 14,
                    color: CleverFitTheme.cleverBlue,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${data['calories']} kcal · '
                  '${data['protein']} g proteína · '
                  '${data['fat']} g grasa · '
                  '${data['carbs']} g hidratos',
                  style: const TextStyle(
                    fontSize: 12,
                    color: CleverFitTheme.cleverBlue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
    }