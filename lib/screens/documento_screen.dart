import 'package:flutter/material.dart';
import '../services/documento_service.dart';

class DocumentoScreen extends StatefulWidget {
  const DocumentoScreen({super.key});

  @override
  State<DocumentoScreen> createState() => _DocumentoScreenState();
}

class _DocumentoScreenState extends State<DocumentoScreen> {
  late Future<List<Documento>> _futureDocumentos;

  @override
  void initState() {
    super.initState();
    _cargarDocumentos();
  }

  void _cargarDocumentos() {
    setState(() {
      _futureDocumentos = DocumentoService.fetchDocumentos();
    });
  }

  Future<void> _mostrarFormulario({Documento? documento}) async {
    final controller = TextEditingController(
      text: documento?.descripcion ?? '',
    );
    final isEditing = documento != null;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Editar Documento' : 'Nuevo Documento'),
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
        await DocumentoService.actualizarDocumento(documento.id, descripcion);
      } else {
        await DocumentoService.crearDocumento(descripcion);
      }

      if (!mounted) return;
      _cargarDocumentos();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Documento ${isEditing ? 'actualizado' : 'creado'}'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Error al guardar documento')),
      );
    }
  }

  Future<void> _eliminarDocumento(int id) async {
    try {
      await DocumentoService.eliminarDocumento(id);
      if (!mounted) return;
      _cargarDocumentos();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('🗑️ Documento eliminado')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ No se pudo eliminar el documento')),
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
        tooltip: 'Agregar documento',
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Documento>>(
        future: _futureDocumentos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'No se pudo cargar la lista de documentos.\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          final documentos = snapshot.data!;
          if (documentos.isEmpty) {
            return const Center(
              child: Text(
                'No hay documentos registrados.',
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: documentos.length,
            itemBuilder: (context, index) {
              final doc = documentos[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: const Icon(Icons.description),
                  title: Text(doc.descripcion),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _mostrarFormulario(documento: doc),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _eliminarDocumento(doc.id),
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
