import 'package:flutter/material.dart';
import 'package:solicitudes_en_la_app/screens/estudiante_screen.dart';
import 'package:solicitudes_en_la_app/screens/documento_screen.dart';
import 'package:solicitudes_en_la_app/screens/especialidad_screen.dart';
import 'package:solicitudes_en_la_app/screens/estatus_screen.dart';
import 'package:solicitudes_en_la_app/screens/solicitud_form_screen.dart';
import 'package:solicitudes_en_la_app/screens/solicitudes_registradas_screen.dart';
import 'package:solicitudes_en_la_app/screens/acerca_screen.dart';
import 'package:solicitudes_en_la_app/screens/estadisticas_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Solicitudes App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFE3F2FD),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1565C0),
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontSize: 16, color: Colors.black87),
          titleMedium: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF1565C0),
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.black87,
          contentTextStyle: TextStyle(color: Colors.white),
        ),
      ),
      home: const HomeNavigation(),
    );
  }
}

class HomeNavigation extends StatefulWidget {
  const HomeNavigation({super.key});

  @override
  State<HomeNavigation> createState() => _HomeNavigationState();
}

class _HomeNavigationState extends State<HomeNavigation> {
  int currentIndex = 0;

  final List<Widget> screens = [
    EstudiantesScreen(),
    DocumentoScreen(),
    EspecialidadScreen(),
    EstatusScreen(),
    SolicitudFormScreen(),
    SolicitudesRegistradasScreen(),
    AcercaScreen(),
    EstadisticasScreen(),
  ];

  final List<String> titles = [
    'Estudiantes',
    'Documentos',
    'Especialidades',
    'Estatus',
    'Crear Solicitud',
    'Solicitudes Registradas',
    'Acerca de',
    'Estadísticas',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titles[currentIndex])),
      body: screens[currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) => setState(() => currentIndex = index),
        selectedItemColor: Colors.indigo,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Estudiantes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description),
            label: 'Documentos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school),
            label: 'Especialidad',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.verified), label: 'Estatus'),
          BottomNavigationBarItem(
            icon: Icon(Icons.edit_note),
            label: 'Formulario',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Solicitudes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info_outline),
            label: 'Acerca de',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Estadísticas',
          ),
        ],
      ),
    );
  }
}
