import 'package:flutter/material.dart';
import '../services/solicitud.dart';
import '../models/solicitud_model.dart';

class EstadisticasScreen extends StatefulWidget {
  const EstadisticasScreen({super.key});

  @override
  State<EstadisticasScreen> createState() => _EstadisticasScreenState();
}

class _EstadisticasScreenState extends State<EstadisticasScreen> {
  List<SolicitudModel> todas = [];
  bool cargando = true;
  bool errorCarga = false;
  String? mensajeError;

  Map<String, int> porDocumento = {};
  Map<String, int> porEspecialidad = {};
  Map<String, int> porEstatus = {};

  Future<void> cargarEstadisticas() async {
    setState(() {
      cargando = true;
      errorCarga = false;
      mensajeError = null;
    });

    try {
      final resultado = await SolicitudService.obtenerSolicitudes();
      if (!mounted) return;

      final doc = <String, int>{};
      final esp = <String, int>{};
      final est = <String, int>{};

      for (var s in resultado) {
        doc[s.documentoDescripcion] = (doc[s.documentoDescripcion] ?? 0) + 1;
        esp[s.especialidadDescripcion] =
            (esp[s.especialidadDescripcion] ?? 0) + 1;
        est[s.estatusDescripcion] = (est[s.estatusDescripcion] ?? 0) + 1;
      }

      setState(() {
        todas = resultado;
        porDocumento = doc;
        porEspecialidad = esp;
        porEstatus = est;
        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        cargando = false;
        errorCarga = true;
        mensajeError = e.toString();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    cargarEstadisticas();
  }

  Widget buildGrupo(String titulo, Map<String, int> datos) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...datos.entries.map((e) => Text('${e.key}: ${e.value}')),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : errorCarga
          ? Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    '❌ Error al cargar estadísticas:\n$mensajeError',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, color: Colors.red),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                    onPressed: cargarEstadisticas,
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: ListView(
                children: [
                  const Icon(
                    Icons.bar_chart,
                    size: 64,
                    color: Color(0xFF1565C0),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '📊 Estadísticas Generales (${todas.length} registros)',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  buildGrupo('Por Documento', porDocumento),
                  buildGrupo('Por Especialidad', porEspecialidad),
                  buildGrupo('Por Estatus', porEstatus),
                ],
              ),
            ),
    );
  }
}
