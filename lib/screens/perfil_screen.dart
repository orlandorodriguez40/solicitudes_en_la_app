import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'welcome_screen.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final nombreController = TextEditingController();
  final rolController = TextEditingController();
  final imagenController = TextEditingController();

  String imagenUrl = 'https://cdn-icons-png.flaticon.com/512/3135/3135715.png';

  @override
  void initState() {
    super.initState();
    cargarPerfil();
  }

  Future<void> cargarPerfil() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      nombreController.text = prefs.getString('nombre') ?? 'Orlando';
      rolController.text = prefs.getString('rol') ?? 'Desarrollador';
      imagenController.text = prefs.getString('imagenUrl') ?? imagenUrl;
    });
  }

  Future<void> guardarPerfil() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('nombre', nombreController.text);
    await prefs.setString('rol', rolController.text);
    await prefs.setString('imagenUrl', imagenController.text);

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('✅ Perfil guardado')));
  }

  void _volverABienvenida() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3F2FD),
      appBar: AppBar(
        title: const Text('Perfil'),
        backgroundColor: const Color(0xFF1565C0),
        actions: [
          IconButton(
            icon: const Icon(Icons.power_settings_new),
            onPressed: _volverABienvenida,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: NetworkImage(imagenController.text),
              backgroundColor: Colors.grey[200],
            ),
            const SizedBox(height: 24),
            TextField(
              controller: nombreController,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: rolController,
              decoration: const InputDecoration(
                labelText: 'Rol',
                prefixIcon: Icon(Icons.work),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: imagenController,
              decoration: const InputDecoration(
                labelText: 'URL de imagen',
                prefixIcon: Icon(Icons.image),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: guardarPerfil,
              icon: const Icon(Icons.save),
              label: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
