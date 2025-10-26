import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'package:solicitudes_en_la_app/screens/solicitud_edit_screen.dart';
import 'welcome_screen.dart';
import '../models/estadistica.dart';
import 'package:solicitudes_en_la_app/services/solicitud.dart';

class SolicitudesScreen extends StatefulWidget {
  const SolicitudesScreen({super.key});

  @override
  State<SolicitudesScreen> createState() => _SolicitudesScreenState();
}

class _SolicitudesScreenState extends State<SolicitudesScreen> {
  late Future<List<SolicitudDetalle>> solicitudes;
  late Future<List<Estadistica>> estadisticas;
  final logger = Logger();

  @override
  void initState() {
    super.initState();
    solicitudes = SolicitudService.fetchSolicitudes();
    estadisticas = EstadisticaService.fetchEstadisticas();
  }

  Future<void> eliminarSolicitud(int id) async {
    try {
      await SolicitudService.eliminarSolicitud(id);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('🗑️ Solicitud eliminada')));
      setState(() {
        solicitudes = SolicitudService.fetchSolicitudes();
        estadisticas = EstadisticaService.fetchEstadisticas();
      });
    } catch (e) {
      logger.e('Error al eliminar solicitud: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Error al eliminar solicitud: $e')),
      );
    }
  }

  void confirmarEliminacion(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar solicitud?'),
        content: const Text('Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              eliminarSolicitud(id);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  Color getEstatusColor(String estatus) {
    switch (estatus.toLowerCase()) {
      case 'pendiente':
        return Colors.orange;
      case 'aprobado':
        return Colors.green;
      case 'rechazado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget buildEstadisticas() {
    return FutureBuilder<List<Estadistica>>(
      future: estadisticas,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(12),
            child: LinearProgressIndicator(),
          );
        } else if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Text('❌ Error al cargar estadísticas: ${snapshot.error}'),
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(12),
            child: Text('No hay estadísticas disponibles.'),
          );
        } else {
          final lista = snapshot.data!;
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '📊 Estadísticas de solicitudes',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...lista.map((e) => Text('• ${e.categoria}: ${e.cantidad}')),
              ],
            ),
          );
        }
      },
    );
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
        title: const Text('Solicitudes Registradas'),
        backgroundColor: const Color(0xFF1565C0),
        actions: [
          IconButton(
            icon: const Icon(Icons.power_settings_new),
            onPressed: _volverABienvenida,
          ),
        ],
      ),
      body: Column(
        children: [
          buildEstadisticas(),
          Expanded(
            child: FutureBuilder<List<SolicitudDetalle>>(
              future: solicitudes,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('❌ ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('No hay solicitudes registradas.'),
                  );
                } else {
                  final lista = snapshot.data!;
                  return ListView.builder(
                    itemCount: lista.length,
                    itemBuilder: (context, index) {
                      final solicitud = lista[index];
                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: Colors.blue.shade100,
                                    child: Text('${solicitud.id}'),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      solicitud.estudiante,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.blue,
                                    ),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => SolicitudEditScreen(
                                            solicitudId: solicitud.id,
                                            estudianteId:
                                                int.tryParse(
                                                  solicitud.estudiante,
                                                ) ??
                                                0,
                                            especialidadId:
                                                int.tryParse(
                                                  solicitud.especialidad,
                                                ) ??
                                                0,
                                            documentoId:
                                                int.tryParse(
                                                  solicitud.documento,
                                                ) ??
                                                0,
                                            estatusId:
                                                int.tryParse(
                                                  solicitud.estatus,
                                                ) ??
                                                0,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () =>
                                        confirmarEliminacion(solicitud.id),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '📘 Especialidad: ${solicitud.especialidad}',
                              ),
                              Text('📄 Documento: ${solicitud.documento}'),
                              Row(
                                children: [
                                  const Text('📌 Estatus: '),
                                  Chip(
                                    label: Text(solicitud.estatus),
                                    backgroundColor: getEstatusColor(
                                      solicitud.estatus,
                                    ),
                                    labelStyle: const TextStyle(
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
