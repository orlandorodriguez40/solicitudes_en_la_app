import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/solicitud.dart';
import '../services/documento_service.dart';
import '../services/especialidad_service.dart';
import '../services/estatus_service.dart';
import '../models/solicitud_resumen.dart';
import 'solicitud_confirmacion_screen.dart';

class SolicitudNuevaScreen extends StatefulWidget {
  const SolicitudNuevaScreen({super.key});

  @override
  State<SolicitudNuevaScreen> createState() => _SolicitudNuevaScreenState();
}

class _SolicitudNuevaScreenState extends State<SolicitudNuevaScreen> {
  final _formKey = GlobalKey<FormState>();
  final cedulaController = TextEditingController();
  final observacionController = TextEditingController(); // ✅ Nuevo controlador

  List<Map<String, dynamic>> especialidades = [];
  List<Map<String, dynamic>> documentos = [];
  List<Map<String, dynamic>> estatus = [];

  int? especialidadId;
  int? documentoId;
  int? estatusId;

  bool cargando = true;

  Future<void> cargarOpciones() async {
    try {
      final espRes = await EspecialidadService.fetchEspecialidades();
      final docRes = await DocumentoService.fetchDocumentos();
      final estRes = await EstatusService.fetchEstatus();

      if (!mounted) return;
      setState(() {
        especialidades = espRes
            .map((e) => {'id': e.id, 'descripcion': e.descripcion})
            .toList();
        documentos = docRes
            .map((d) => {'id': d.id, 'descripcion': d.descripcion})
            .toList();
        estatus = estRes
            .map((s) => {'id': s.id, 'descripcion': s.descripcion})
            .toList();
        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('❌ Error al cargar opciones: $e')));
    }
  }

  Future<void> crearSolicitud() async {
    if (!_formKey.currentState!.validate()) return;

    final cedula = cedulaController.text.trim();
    final observacion = observacionController.text.trim();
    final fechaSolicitud = DateFormat(
      'yyyy-MM-dd HH:mm:ss',
    ).format(DateTime.now());

    if (cedula.isEmpty ||
        especialidadId == null ||
        documentoId == null ||
        estatusId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Completa todos los campos')),
      );
      return;
    }

    final especialidadTexto = especialidades.firstWhere(
      (e) => e['id'] == especialidadId,
    )['descripcion'];
    final documentoTexto = documentos.firstWhere(
      (d) => d['id'] == documentoId,
    )['descripcion'];
    final estatusTexto = estatus.firstWhere(
      (s) => s['id'] == estatusId,
    )['descripcion'];

    try {
      await SolicitudService.crearSolicitud(
        estudiante: cedula,
        documento: documentoId.toString(),
        especialidad: especialidadId.toString(),
        estatus: estatusId.toString(),
        observacion: observacion,
        fecha: fechaSolicitud,
      );

      if (!mounted) return;

      SolicitudResumen.guardar(
        cedula: cedula,
        especialidad: especialidadTexto,
        documento: documentoTexto,
        estatus: estatusTexto,
      );

      // ✅ Limpiar campos
      cedulaController.clear();
      observacionController.clear();
      setState(() {
        especialidadId = null;
        documentoId = null;
        estatusId = null;
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SolicitudConfirmacionScreen(
            cedula: cedula,
            especialidad: especialidadTexto,
            documento: documentoTexto,
            estatus: estatusTexto,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('❌ Error al crear solicitud: $e')));
    }
  }

  @override
  void initState() {
    super.initState();
    cargarOpciones();
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Nueva Solicitud')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: cedulaController,
                decoration: const InputDecoration(
                  labelText: 'Cédula del estudiante',
                ),
                keyboardType: TextInputType.number,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Ingresa la cédula'
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: especialidadId,
                decoration: const InputDecoration(labelText: 'Especialidad'),
                items: especialidades
                    .map(
                      (e) => DropdownMenuItem<int>(
                        value: e['id'],
                        child: Text(e['descripcion']),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => especialidadId = value),
                validator: (value) =>
                    value == null ? 'Selecciona una especialidad' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: documentoId,
                decoration: const InputDecoration(labelText: 'Documento'),
                items: documentos
                    .map(
                      (d) => DropdownMenuItem<int>(
                        value: d['id'],
                        child: Text(d['descripcion']),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => documentoId = value),
                validator: (value) =>
                    value == null ? 'Selecciona un documento' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: estatusId,
                decoration: const InputDecoration(labelText: 'Estatus'),
                items: estatus
                    .map(
                      (s) => DropdownMenuItem<int>(
                        value: s['id'],
                        child: Text(s['descripcion']),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => estatusId = value),
                validator: (value) =>
                    value == null ? 'Selecciona un estatus' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: observacionController, // ✅ Usar controlador
                decoration: const InputDecoration(labelText: 'Observación'),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: crearSolicitud,
                child: const Text('Crear Solicitud'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
