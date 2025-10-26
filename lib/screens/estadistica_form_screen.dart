import 'package:flutter/material.dart';
import '../models/estadistica_model.dart';
import '../services/estadisticas_service.dart';

class EstadisticaFormScreen extends StatefulWidget {
  final Estadistica? estadistica;

  const EstadisticaFormScreen({super.key, this.estadistica});

  @override
  State<EstadisticaFormScreen> createState() => _EstadisticaFormScreenState();
}

class _EstadisticaFormScreenState extends State<EstadisticaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = EstadisticasService();

  late TextEditingController _tituloController;
  late TextEditingController _descripcionController;
  late TextEditingController _solicitudesController;
  late TextEditingController _estudiantesController;

  bool loading = false;

  @override
  void initState() {
    super.initState();
    _tituloController = TextEditingController(
      text: widget.estadistica?.titulo ?? '',
    );
    _descripcionController = TextEditingController(
      text: widget.estadistica?.descripcion ?? '',
    );
    _solicitudesController = TextEditingController(
      text: widget.estadistica?.totalSolicitudes.toString() ?? '0',
    );
    _estudiantesController = TextEditingController(
      text: widget.estadistica?.totalEstudiantes.toString() ?? '0',
    );
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    _solicitudesController.dispose();
    _estudiantesController.dispose();
    super.dispose();
  }

  Future<void> guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final nueva = Estadistica(
      titulo: _tituloController.text.trim(),
      descripcion: _descripcionController.text.trim(),
      totalSolicitudes: int.tryParse(_solicitudesController.text.trim()) ?? 0,
      totalEstudiantes: int.tryParse(_estudiantesController.text.trim()) ?? 0,
    );

    setState(() => loading = true);

    try {
      if (widget.estadistica == null) {
        await _service.create(nueva);
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('✅ Estadística creada')));
      } else {
        await _service.update(widget.estadistica!.id!, nueva);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Estadística actualizada')),
        );
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('❌ Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Widget buildTextField(
    String label,
    TextEditingController controller, {
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) =>
            value == null || value.trim().isEmpty ? 'Campo obligatorio' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.estadistica != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar estadística' : 'Nueva estadística'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              buildTextField('Título', _tituloController),
              buildTextField('Descripción', _descripcionController),
              buildTextField(
                'Total de solicitudes',
                _solicitudesController,
                isNumber: true,
              ),
              buildTextField(
                'Total de estudiantes',
                _estudiantesController,
                isNumber: true,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: Text(isEditing ? 'Actualizar' : 'Guardar'),
                onPressed: loading ? null : guardar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
