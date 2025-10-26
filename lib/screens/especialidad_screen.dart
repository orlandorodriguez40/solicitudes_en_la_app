import 'package:flutter/material.dart';
import '../services/especialidad_service.dart';

class EspecialidadScreen extends StatefulWidget {
  const EspecialidadScreen({super.key});

  @override
  State<EspecialidadScreen> createState() => _EspecialidadScreenState();
}

class _EspecialidadScreenState extends State<EspecialidadScreen> {
  late Future<List<Especialidad>> _futureEspecialidades;

  @override
  void initState() {
    super.initState();
    _cargarEspecialidades();
  }

  void _cargarEspecialidades() {
    setState(() {
      _futureEspecialidades = EspecialidadService.fetchEspecialidades();
    });
  }

  Future<void> _mostrarFormulario({Especialidad? especialidad}) async {
    final controller = TextEditingController(
      text: especialidad?.descripcion ?? '',
    );
    final isEditing = especialidad != null;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Editar Especialidad' : 'Nueva Especialidad'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Descripción'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (result != true) return;

    final descripcion = controller.text.trim();
    if (descripcion.isEmpty) return;

    try {
      if (isEditing) {
        await EspecialidadService.actualizarEspecialidad(
          especialidad.id,
          descripcion,
        );
      } else {
        await EspecialidadService.crearEspecialidad(descripcion);
      }

      if (!mounted) return;
      _cargarEspecialidades();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '✅ Especialidad ${isEditing ? 'actualizada' : 'creada'}',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Error al guardar especialidad')),
      );
    }
  }

  Future<void> _eliminarEspecialidad(int id) async {
    try {
      await EspecialidadService.eliminarEspecialidad(id);
      if (!mounted) return;
      _cargarEspecialidades();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('🗑️ Especialidad eliminada')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ No se pudo eliminar la especialidad')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarFormulario(),
        backgroundColor: Colors.green,
        tooltip: 'Agregar especialidad',
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Especialidad>>(
        future: _futureEspecialidades,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error al cargar especialidades.\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          final especialidades = snapshot.data!;
          if (especialidades.isEmpty) {
            return const Center(
              child: Text('No hay especialidades registradas.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: especialidades.length,
            itemBuilder: (context, index) {
              final esp = especialidades[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: const Icon(Icons.medical_services),
                  title: Text(esp.descripcion),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _mostrarFormulario(especialidad: esp),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _eliminarEspecialidad(esp.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
