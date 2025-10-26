import 'package:flutter/material.dart';
import '../services/documento_service.dart';
import '../services/especialidad_service.dart';
import '../services/estatus_service.dart';
import '../services/estudiante_service.dart';
import '../services/solicitud.dart';
import 'package:intl/intl.dart';

class SolicitudFormScreen extends StatefulWidget {
  const SolicitudFormScreen({super.key});

  @override
  State<SolicitudFormScreen> createState() => _SolicitudFormScreenState();
}

class _SolicitudFormScreenState extends State<SolicitudFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final observacionController = TextEditingController();
  bool cargando = true;

  List<Map<String, dynamic>> estudiantesDisponibles = [];
  List<Map<String, dynamic>> documentosDisponibles = [];
  List<Map<String, dynamic>> especialidadesDisponibles = [];
  List<Map<String, dynamic>> estatusDisponibles = [];

  int? estudianteId;
  int? documentoId;
  int? especialidadId;
  int? estatusId;
  late String fechaSolicitud;

  Future<void> cargarOpciones() async {
    try {
      final estuRes = await EstudianteService.fetchEstudiantes();
      final docRes = await DocumentoService.fetchDocumentos();
      final espRes = await EspecialidadService.fetchEspecialidades();
      final estRes = await EstatusService.fetchEstatus();

      if (!mounted) return;
      setState(() {
        estudiantesDisponibles = estuRes
            .map((e) => {'id': e.id, 'nombre': e.nombres})
            .toList();
        documentosDisponibles = docRes
            .map((d) => {'id': d.id, 'descripcion': d.descripcion})
            .toList();
        especialidadesDisponibles = espRes
            .map((e) => {'id': e.id, 'descripcion': e.descripcion})
            .toList();
        estatusDisponibles = estRes
            .map((s) => {'id': s.id, 'descripcion': s.descripcion})
            .toList();
        fechaSolicitud = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());
        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('❌ Error al cargar opciones: $e')));
    }
  }

  Future<void> guardarSolicitud() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await SolicitudService.crearSolicitud(
        estudiante: estudianteId.toString(),
        documento: documentoId.toString(),
        especialidad: especialidadId.toString(),
        estatus: estatusId.toString(),
        observacion: observacionController.text,
        fecha: fechaSolicitud,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Solicitud guardada exitosamente')),
      );

      setState(() {
        estudianteId = null;
        documentoId = null;
        especialidadId = null;
        estatusId = null;
        observacionController.clear();
        fechaSolicitud = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Error al guardar solicitud: $e')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    cargarOpciones();
  }

  @override
  void dispose() {
    observacionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<int>(
                value: estudianteId,
                decoration: const InputDecoration(labelText: 'Estudiante'),
                items: estudiantesDisponibles
                    .map(
                      (e) => DropdownMenuItem<int>(
                        value: e['id'] as int,
                        child: Text(e['nombre']),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => estudianteId = value),
                validator: (value) =>
                    value == null ? 'Selecciona un estudiante' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: documentoId,
                decoration: const InputDecoration(labelText: 'Documento'),
                items: documentosDisponibles
                    .map(
                      (doc) => DropdownMenuItem<int>(
                        value: doc['id'] as int,
                        child: Text(doc['descripcion']),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => documentoId = value),
                validator: (value) =>
                    value == null ? 'Selecciona un documento' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: especialidadId,
                decoration: const InputDecoration(labelText: 'Especialidad'),
                items: especialidadesDisponibles
                    .map(
                      (esp) => DropdownMenuItem<int>(
                        value: esp['id'] as int,
                        child: Text(esp['descripcion']),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => especialidadId = value),
                validator: (value) =>
                    value == null ? 'Selecciona una especialidad' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: estatusId,
                decoration: const InputDecoration(labelText: 'Estatus'),
                items: estatusDisponibles
                    .map(
                      (est) => DropdownMenuItem<int>(
                        value: est['id'] as int,
                        child: Text(est['descripcion']),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => estatusId = value),
                validator: (value) =>
                    value == null ? 'Selecciona un estatus' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: observacionController,
                decoration: const InputDecoration(labelText: 'Observación'),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: fechaSolicitud,
                decoration: const InputDecoration(
                  labelText: 'Fecha de solicitud',
                ),
                enabled: false,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Guardar Solicitud'),
                onPressed: guardarSolicitud,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
