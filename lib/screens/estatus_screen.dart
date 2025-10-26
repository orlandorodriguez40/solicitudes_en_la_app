import 'package:flutter/material.dart';
import '../services/estatus_service.dart';

class EstatusScreen extends StatefulWidget {
  const EstatusScreen({super.key});

  @override
  State<EstatusScreen> createState() => _EstatusScreenState();
}

class _EstatusScreenState extends State<EstatusScreen> {
  late Future<List<Estatus>> _futureEstatus;

  @override
  void initState() {
    super.initState();
    _cargarEstatus();
  }

  void _cargarEstatus() {
    setState(() {
      _futureEstatus = EstatusService.fetchEstatus();
    });
  }

  Future<void> _mostrarFormulario({Estatus? estatus}) async {
    final controller = TextEditingController(text: estatus?.descripcion ?? '');
    final isEditing = estatus != null;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Editar Estatus' : 'Nuevo Estatus'),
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
        await EstatusService.actualizarEstatus(estatus.id, descripcion);
      } else {
        await EstatusService.crearEstatus(descripcion);
      }

      if (!mounted) return;
      _cargarEstatus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Estatus ${isEditing ? 'actualizado' : 'creado'}'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Error al guardar estatus')),
      );
    }
  }

  Future<void> _eliminarEstatus(int id) async {
    try {
      await EstatusService.eliminarEstatus(id);
      if (!mounted) return;
      _cargarEstatus();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('🗑️ Estatus eliminado')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ No se pudo eliminar el estatus')),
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
        tooltip: 'Agregar estatus',
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Estatus>>(
        future: _futureEstatus,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error al cargar estatus.\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          final estatusList = snapshot.data!;
          if (estatusList.isEmpty) {
            return const Center(child: Text('No hay estatus registrados.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: estatusList.length,
            itemBuilder: (context, index) {
              final est = estatusList[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: const Icon(Icons.verified),
                  title: Text(est.descripcion),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _mostrarFormulario(estatus: est),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _eliminarEstatus(est.id),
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
