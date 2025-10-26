import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/estudiante_service.dart';
import '../services/especialidad_service.dart';
import '../services/documento_service.dart';
import '../services/estatus_service.dart';
import 'package:solicitudes_en_la_app/services/solicitud.dart';

class SolicitudEditScreen extends StatefulWidget {
  final int solicitudId;
  final int estudianteId;
  final int especialidadId;
  final int documentoId;
  final int estatusId;

  const SolicitudEditScreen({
    super.key,
    required this.solicitudId,
    required this.estudianteId,
    required this.especialidadId,
    required this.documentoId,
    required this.estatusId,
  });

  @override
  State<SolicitudEditScreen> createState() => _SolicitudEditScreenState();
}

class _SolicitudEditScreenState extends State<SolicitudEditScreen> {
  int? selectedEstudianteId;
  int? selectedEspecialidadId;
  int? selectedDocumentoId;
  int? selectedEstatusId;

  late Future<List<Estudiante>> estudiantes;
  late Future<List<Especialidad>> especialidades;
  late Future<List<Documento>> documentos;
  late Future<List<Estatus>> estatus;

  @override
  void initState() {
    super.initState();
    selectedEstudianteId = widget.estudianteId;
    selectedEspecialidadId = widget.especialidadId;
    selectedDocumentoId = widget.documentoId;
    selectedEstatusId = widget.estatusId;

    estudiantes = EstudianteService.fetchEstudiantes();
    especialidades = EspecialidadService.fetchEspecialidades();
    documentos = DocumentoService.fetchDocumentos();
    estatus = EstatusService.fetchEstatus();
  }

  Future<void> actualizarSolicitud() async {
    final fechaSolicitud = DateFormat(
      'yyyy-MM-dd HH:mm',
    ).format(DateTime.now());

    try {
      await SolicitudService.actualizarSolicitud(
        id: widget.solicitudId,
        estudiante: selectedEstudianteId.toString(),
        documento: selectedDocumentoId.toString(),
        especialidad: selectedEspecialidadId.toString(),
        estatus: selectedEstatusId.toString(),
        observacion: null,
        fecha: fechaSolicitud,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('✅ Solicitud actualizada')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('❌ Error al actualizar: $e')));
    }
  }

  Widget buildDropdown<T>(
    Future<List<T>> future,
    String label,
    int? selectedId,
    void Function(int?) onChanged,
    String Function(T) getLabel,
    int Function(T) getId,
  ) {
    return FutureBuilder<List<T>>(
      future: future,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CircularProgressIndicator();
        final items = snapshot.data!;
        return DropdownButtonFormField<int>(
          decoration: InputDecoration(labelText: label),
          value: selectedId,
          items: items.map((item) {
            return DropdownMenuItem<int>(
              value: getId(item),
              child: Text(getLabel(item)),
            );
          }).toList(),
          onChanged: onChanged,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar Solicitud')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            buildDropdown<Estudiante>(
              estudiantes,
              'Estudiante',
              selectedEstudianteId,
              (id) => setState(() => selectedEstudianteId = id),
              (e) => e.nombres,
              (e) => e.id,
            ),
            const SizedBox(height: 16),
            buildDropdown<Especialidad>(
              especialidades,
              'Especialidad',
              selectedEspecialidadId,
              (id) => setState(() => selectedEspecialidadId = id),
              (e) => e.descripcion,
              (e) => e.id,
            ),
            const SizedBox(height: 16),
            buildDropdown<Documento>(
              documentos,
              'Documento',
              selectedDocumentoId,
              (id) => setState(() => selectedDocumentoId = id),
              (d) => d.descripcion,
              (d) => d.id,
            ),
            const SizedBox(height: 16),
            buildDropdown<Estatus>(
              estatus,
              'Estatus',
              selectedEstatusId,
              (id) => setState(() => selectedEstatusId = id),
              (s) => s.descripcion,
              (s) => s.id,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed:
                  (selectedEstudianteId != null &&
                      selectedEspecialidadId != null &&
                      selectedDocumentoId != null &&
                      selectedEstatusId != null)
                  ? actualizarSolicitud
                  : null,
              child: const Text('Guardar Cambios'),
            ),
          ],
        ),
      ),
    );
  }
}
