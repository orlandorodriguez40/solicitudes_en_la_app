import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'welcome_screen.dart';
import 'estudiante_screen.dart';
import 'documento_screen.dart';
import 'solicitud_form_screen.dart';
import 'solicitudes_screen.dart';
import 'perfil_screen.dart';
import 'especialidad_screen.dart';
import 'estatus_screen.dart';
import 'solicitud_resumen_screen.dart';
import '../models/solicitud_resumen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  String nombre = 'Orlando';
  String rol = 'Desarrollador';
  String imagenUrl = 'https://cdn-icons-png.flaticon.com/512/3135/3135715.png';

  late AnimationController _controller;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    cargarPerfil();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> cargarPerfil() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      nombre = prefs.getString('nombre') ?? nombre;
      rol = prefs.getString('rol') ?? rol;
      imagenUrl = prefs.getString('imagenUrl') ?? imagenUrl;
    });
  }

  void _navigate(BuildContext context, Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    if (!mounted) return;
    await cargarPerfil();
  }

  void _confirmarCerrarSesion(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Cerrar sesión?'),
        content: const Text('Volverás a la pantalla de bienvenida.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _cerrarSesionSeguro();
            },
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }

  Future<void> _cerrarSesionSeguro() async {
    await _controller.reverse();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
    );
  }

  void _mostrarAcercaDe(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Acerca de la App'),
        content: const Text(
          '📌 Gestión de Solicitudes\n\n'
          'Esta aplicación permite registrar, consultar y administrar solicitudes estudiantiles de forma eficiente.\n\n'
          '🛠️ Desarrollada por Orlando con el apoyo de Copilot 🤝\n\n'
          '📦 Versión: 1.0.0\n'
          '📅 Última actualización: 20 de octubre de 2025',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildInicio() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 40,
            backgroundImage: NetworkImage(imagenUrl),
            backgroundColor: Colors.white,
          ),
          const SizedBox(height: 12),
          Text(
            '¡Bienvenido, $nombre!',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          Text(
            rol,
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 32),
          Card(
            elevation: 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Column(
                children: [
                  if (SolicitudResumen.tieneDatos)
                    _buildButton(
                      icon: Icons.receipt_long,
                      label: 'Resumen de última solicitud',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SolicitudResumenScreen(
                              cedula: SolicitudResumen.cedula,
                              especialidad: SolicitudResumen.especialidad,
                              documento: SolicitudResumen.documento,
                              estatus: SolicitudResumen.estatus,
                            ),
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: 12),
                  _buildButton(
                    icon: Icons.info_outline,
                    label: 'Acerca de',
                    onTap: () => _mostrarAcercaDe(context),
                  ),
                  const SizedBox(height: 12),
                  _buildButton(
                    icon: Icons.list_alt,
                    label: 'Solicitudes Registradas',
                    screen: const SolicitudesScreen(),
                  ),
                  const SizedBox(height: 12),
                  _buildButton(
                    icon: Icons.edit_note,
                    label: 'Crear Solicitud',
                    screen: const SolicitudFormScreen(),
                  ),
                  const SizedBox(height: 12),
                  _buildButton(
                    icon: Icons.person,
                    label: 'Estudiantes',
                    screen: const EstudiantesScreen(),
                  ),
                  const SizedBox(height: 12),
                  _buildButton(
                    icon: Icons.medical_services,
                    label: 'Especialidades',
                    screen: const EspecialidadScreen(),
                  ),
                  const SizedBox(height: 12),
                  _buildButton(
                    icon: Icons.description,
                    label: 'Documentos',
                    screen: const DocumentoScreen(),
                  ),
                  const SizedBox(height: 12),
                  _buildButton(
                    icon: Icons.verified,
                    label: 'Estatus',
                    screen: const EstatusScreen(),
                  ),
                  const SizedBox(height: 12),
                  _buildButton(
                    icon: Icons.account_circle,
                    label: 'Perfil',
                    screen: const PerfilScreen(),
                  ),
                  const SizedBox(height: 12),
                  _buildButton(
                    icon: Icons.logout,
                    label: 'Cerrar sesión',
                    onTap: () => _confirmarCerrarSesion(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String label,
    Widget? screen,
    VoidCallback? onTap,
  }) {
    return AnimatedScale(
      scale: 1.0,
      duration: const Duration(milliseconds: 300),
      child: ElevatedButton.icon(
        onPressed: onTap ?? () => _navigate(context, screen!),
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          textStyle: const TextStyle(fontSize: 16),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      _buildInicio(),
      const SolicitudesScreen(),
      const PerfilScreen(),
      const Center(
        child: Text(
          'Configuración',
          style: TextStyle(fontSize: 24, color: Colors.white),
        ),
      ),
    ];

    return FadeTransition(
      opacity: _fadeIn,
      child: Scaffold(
        backgroundColor: const Color(0xFF1565C0),
        body: screens[_selectedIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          selectedItemColor: Colors.blueAccent,
          unselectedItemColor: Colors.grey[300],
          backgroundColor: Colors.white,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
            BottomNavigationBarItem(
              icon: Icon(Icons.list_alt),
              label: 'Solicitudes',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Config.',
            ),
          ],
        ),
      ),
    );
  }
}
