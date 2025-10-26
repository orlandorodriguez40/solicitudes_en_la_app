import 'package:flutter/material.dart';
import '../services/estatus_service.dart';

class EstatusFormScreen extends StatefulWidget {
  final Estatus? estatus;

  const EstatusFormScreen({super.key, this.estatus});

  @override
  State<EstatusFormScreen> createState() => _EstatusFormScreenState();
}

class _EstatusFormScreenState extends State<EstatusFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _descripcionController;

  @override
  void initState() {
    super.initState();
    _descripcionController = TextEditingController(
      text: widget.estatus?.descripcion ?? '',
    );
  }

  Future<void> _guardar() async {
    if (_formKey.currentState!.validate()) {
      final descripcion = _descripcionController.text.trim();
      if (widget.estatus == null) {
        await EstatusService.crearEstatus(descripcion);
      } else {
        await EstatusService.actualizarEstatus(widget.estatus!.id, descripcion);
      }
      if (mounted) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final esEdicion = widget.estatus != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(esEdicion ? 'Editar Estatus' : 'Nuevo Estatus'),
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
