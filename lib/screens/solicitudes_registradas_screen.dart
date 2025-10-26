import 'package:flutter/material.dart';
import '../services/solicitud.dart';
import '../models/solicitud_model.dart';

class SolicitudesRegistradasScreen extends StatefulWidget {
  const SolicitudesRegistradasScreen({super.key});

  @override
  State<SolicitudesRegistradasScreen> createState() =>
      _SolicitudesRegistradasScreenState();
}

class _SolicitudesRegistradasScreenState
    extends State<SolicitudesRegistradasScreen> {
  List<SolicitudModel> todas = [];
  List<SolicitudModel> filtradas = [];
  final filtroController = TextEditingController();
  bool cargando = true;

  Future<void> cargarSolicitudes() async {
    try {
      final resultado = await SolicitudService.obtenerSolicitudes();
      if (!mounted) return;
      setState(() {
        todas = resultado;
        filtradas = resultado;
        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Error al cargar solicitudes: $e')),
      );
    }
  }

  void aplicarFiltro(String texto) {
    final query = texto.toLowerCase();
    setState(() {
      filtradas = todas.where((s) {
        return s.cedula.toLowerCase().contains(query) ||
            s.nombres.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  void initState() {
    super.initState();
    cargarSolicitudes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    controller: filtroController,
                    decoration: const InputDecoration(
                      labelText: 'Buscar por nombre o cédula',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: aplicarFiltro,
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filtradas.length,
                      itemBuilder: (context, index) {
                        final s = filtradas[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Registro #${index + 1}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text('Estudiante: ${s.cedula} - ${s.nombres}'),
                                Text('Documento: ${s.documentoDescripcion}'),
                                Text(
                                  'Especialidad: ${s.especialidadDescripcion}',
                                ),
                                Text('Estatus: ${s.estatusDescripcion}'),
                                Text('Fecha: ${s.fechaSolicitud}'),
                                Text(
                                  'Observación: ${s.observacion ?? 'Sin observación'}',
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
