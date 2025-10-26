import 'package:flutter/material.dart';
import 'package:solicitudes_en_la_app/services/estudiante_service.dart';

class EstudiantesScreen extends StatefulWidget {
  const EstudiantesScreen({super.key});

  @override
  State<EstudiantesScreen> createState() => _EstudiantesScreenState();
}

class _EstudiantesScreenState extends State<EstudiantesScreen> {
  late Future<List<Estudiante>> _estudiantesFuture;
  String _busquedaTexto = '';

  @override
  void initState() {
    super.initState();
    _estudiantesFuture = EstudianteService.fetchEstudiantes();
  }

  void _filtrar(String texto) {
    setState(() {
      _busquedaTexto = texto.trim().toLowerCase();
    });
  }

  Future<void> _crearOActualizarEstudiante({Estudiante? estudiante}) async {
    final nombreController = TextEditingController(
      text: estudiante?.nombres ?? '',
    );
    final cedulaController = TextEditingController(
      text: estudiante?.cedula ?? '',
    );
    final isEditing = estudiante != null;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isEditing ? 'Editar Estudiante' : 'Nuevo Estudiante'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nombreController,
              decoration: const InputDecoration(labelText: 'Nombres'),
            ),
            TextField(
              controller: cedulaController,
              decoration: const InputDecoration(labelText: 'Cédula'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (result != true) return;

    final nombres = nombreController.text.trim();
    final cedula = cedulaController.text.trim();
    if (nombres.isEmpty || cedula.isEmpty) return;

    try {
      if (isEditing) {
        await EstudianteService.actualizarEstudiante(
          estudiante.id,
          nombres,
          cedula,
        );
      } else {
        await EstudianteService.crearEstudiante(nombres, cedula);
      }

      if (!mounted) return;
      setState(() {
        _estudiantesFuture = EstudianteService.fetchEstudiantes();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '✅ Estudiante ${isEditing ? 'actualizado' : 'creado'} correctamente',
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error al guardar estudiante: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '❌ No se pudo ${isEditing ? 'actualizar' : 'crear'} el estudiante',
          ),
        ),
      );
    }
  }

  Future<void> _eliminarEstudiante(int id) async {
    try {
      await EstudianteService.eliminarEstudiante(id);
      if (!mounted) return;
      setState(() {
        _estudiantesFuture = EstudianteService.fetchEstudiantes();
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('🗑️ Estudiante eliminado')));
    } catch (e) {
      debugPrint('Error al eliminar estudiante: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ No se pudo eliminar el estudiante')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _crearOActualizarEstudiante(),
        backgroundColor: Colors.green,
        tooltip: 'Agregar estudiante',
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Buscar por nombre o cédula',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: _filtrar,
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Estudiante>>(
              future: _estudiantesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return const Center(
                    child: Text('Error al cargar estudiantes'),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('No hay estudiantes registrados'),
                  );
                }

                final estudiantes = snapshot.data!;
                final filtrados = _busquedaTexto.isEmpty
                    ? estudiantes
                    : estudiantes
                          .where(
                            (e) =>
                                e.nombres.toLowerCase().contains(
                                  _busquedaTexto,
                                ) ||
                                e.cedula.toLowerCase().contains(_busquedaTexto),
                          )
                          .toList();

                if (filtrados.isEmpty) {
                  return const Center(
                    child: Text('No se encontraron coincidencias'),
                  );
                }

                return ListView.builder(
                  itemCount: filtrados.length,
                  itemBuilder: (context, index) {
                    final estudiante = filtrados[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: ListTile(
                        title: Text(estudiante.nombres),
                        subtitle: Text('Cédula: ${estudiante.cedula}'),
                        leading: const Icon(Icons.person),
                        trailing: Wrap(
                          spacing: 8,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.orange,
                              ),
                              onPressed: () => _crearOActualizarEstudiante(
                                estudiante: estudiante,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () =>
                                  _eliminarEstudiante(estudiante.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
