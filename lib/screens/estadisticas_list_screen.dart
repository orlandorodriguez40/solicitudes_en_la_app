import 'package:flutter/material.dart';
import '../services/estadisticas_service.dart';
import '../models/estadistica_model.dart';
import 'estadistica_form_screen.dart';

class EstadisticasListScreen extends StatefulWidget {
  const EstadisticasListScreen({super.key});

  @override
  State<EstadisticasListScreen> createState() => _EstadisticasListScreenState();
}

class _EstadisticasListScreenState extends State<EstadisticasListScreen> {
  final EstadisticasService _service = EstadisticasService();
  List<Estadistica> lista = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    cargarEstadisticas();
  }

  Future<void> cargarEstadisticas() async {
    try {
      final data = await _service.getAll();
      if (!mounted) return;
      setState(() {
        lista = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Future<void> eliminarEstadistica(int id) async {
    try {
      await _service.delete(id);
      if (!mounted) return;
      setState(() {
        lista.removeWhere((e) => e.id == id);
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('✅ Estadística eliminada')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('❌ Error al eliminar: $e')));
    }
  }

  Widget buildItem(Estadistica e) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: ListTile(
        title: Text(
          e.titulo,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(e.descripcion),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () async {
                final actualizado = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EstadisticaFormScreen(estadistica: e),
                  ),
                );
                if (actualizado == true && mounted) {
                  cargarEstadisticas();
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => eliminarEstadistica(e.id!),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Estadísticas guardadas')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(child: Text('❌ $error'))
          : lista.isEmpty
          ? const Center(child: Text('No hay estadísticas guardadas'))
          : ListView(children: lista.map(buildItem).toList()),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final creada = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const EstadisticaFormScreen()),
          );
          if (creada == true && mounted) {
            cargarEstadisticas();
          }
        },
      ),
    );
  }
}
