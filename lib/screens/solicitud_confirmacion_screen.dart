import 'package:flutter/material.dart';
import 'welcome_screen.dart';
import 'solicitud_nueva_screen.dart';
import 'solicitud_resumen_screen.dart';
import '../models/solicitud_resumen.dart';

class SolicitudConfirmacionScreen extends StatelessWidget {
  final String cedula;
  final String especialidad;
  final String documento;
  final String estatus;

  const SolicitudConfirmacionScreen({
    super.key,
    required this.cedula,
    required this.especialidad,
    required this.documento,
    required this.estatus,
  });

  void _volverAlMenu(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  void _crearOtraSolicitud(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const SolicitudNuevaScreen()),
    );
  }

  void _verResumen(BuildContext context) {
    // ✅ Guardar resumen antes de mostrarlo
    SolicitudResumen.guardar(
      cedula: cedula,
      especialidad: especialidad,
      documento: documento,
      estatus: estatus,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SolicitudResumenScreen(
          cedula: cedula,
          especialidad: especialidad,
          documento: documento,
          estatus: estatus,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9),
      appBar: AppBar(
        title: const Text('Solicitud Creada'),
        backgroundColor: const Color(0xFF2E7D32),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 80,
                color: Colors.green,
              ),
              const SizedBox(height: 16),
              const Text(
                '✅ La solicitud fue creada exitosamente.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.description),
                label: const Text('Ver resumen'),
                onPressed: () => _verResumen(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.arrow_back),
                label: const Text('Volver'),
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.home),
                label: const Text('Ir al menú principal'),
                onPressed: () => _volverAlMenu(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Crear otra solicitud'),
                onPressed: () => _crearOtraSolicitud(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
