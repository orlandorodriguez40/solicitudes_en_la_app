import 'package:flutter/material.dart';
import '../services/especialidad_service.dart';

class EspecialidadFormScreen extends StatefulWidget {
  final Especialidad? especialidad;

  const EspecialidadFormScreen({super.key, this.especialidad});

  @override
  State<EspecialidadFormScreen> createState() => _EspecialidadFormScreenState();
}

class _EspecialidadFormScreenState extends State<EspecialidadFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _descripcionController;

  @override
  void initState() {
    super.initState();
    _descripcionController = TextEditingController(
      text: widget.especialidad?.descripcion ?? '',
    );
  }

  Future<void> _guardar() async {
    if (_formKey.currentState!.validate()) {
      final descripcion = _descripcionController.text.trim();
      if (widget.especialidad == null) {
        await EspecialidadService.crearEspecialidad(descripcion);
      } else {
        await EspecialidadService.actualizarEspecialidad(
          widget.especialidad!.id,
          descripcion,
        );
      }
      if (mounted) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final esEdicion = widget.especialidad != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(esEdicion ? 'Editar Especialidad' : 'Nueva Especialidad'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _descripcionController,
                decoration: const InputDecoration(labelText: 'Descripción'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _guardar,
                child: Text(esEdicion ? 'Actualizar' : 'Crear'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
