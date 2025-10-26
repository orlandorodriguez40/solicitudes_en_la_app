import 'dart:convert';
import 'package:http/http.dart' as http;

class Documento {
  final int id;
  final String descripcion;

  Documento({required this.id, required this.descripcion});

  factory Documento.fromJson(Map<String, dynamic> json) {
    return Documento(id: json['id'], descripcion: json['descripcion']);
  }
}

class DocumentoService {
  static const String baseUrl = 'https://solicitudes-backend-sfg7.onrender.com';

  static Future<List<Documento>> fetchDocumentos() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/documento'));
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final List<dynamic> data = decoded is List ? decoded : decoded['data'];
        return data.map((e) => Documento.fromJson(e)).toList();
      } else {
        throw Exception('Error del servidor: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  static Future<void> crearDocumento(String descripcion) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/documento'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'descripcion': descripcion}),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Error al crear documento: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al crear documento: $e');
    }
  }

  static Future<void> actualizarDocumento(int id, String descripcion) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/documento/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'descripcion': descripcion}),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'Error al actualizar documento: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error al actualizar documento: $e');
    }
  }

  static Future<void> eliminarDocumento(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/documento/$id'),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Error al eliminar documento: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al eliminar documento: $e');
    }
  }
}
