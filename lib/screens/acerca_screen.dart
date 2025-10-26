import 'package:flutter/material.dart';

class AcercaScreen extends StatelessWidget {
  const AcercaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3F2FD),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.info_outline, size: 64, color: Colors.indigo),
              SizedBox(height: 16),
              Text(
                'Acerca de la App',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text(
                'Esta aplicación fue desarrollada por Orlando para gestionar solicitudes académicas. '
                'Utiliza Flutter en el frontend y Express con PostgreSQL en el backend.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 24),
              Text('Versión 1.0.0', style: TextStyle(color: Colors.grey)),
              SizedBox(height: 16),
              Text(
                'Contacto: orlandorodriguez40@example.com',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 8),
              Text(
                'GitHub: github.com/orlandorodriguez40/solicitudes-backend',
                style: TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
