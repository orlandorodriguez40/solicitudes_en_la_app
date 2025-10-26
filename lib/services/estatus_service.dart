import 'dart:convert';
import 'package:http/http.dart' as http;

class Estatus {
  final int id;
  final String descripcion;

  Estatus({required this.id, required this.descripcion});

  factory Estatus.fromJson(Map<String, dynamic> json) {
    return Estatus(id: json['id'], descripcion: json['descripcion']);
  }
}

class EstatusService {
  static const String baseUrl = 'https://solicitudes-backend-sfg7.onrender.com';

  static Future<List<Estatus>> fetchEstatus() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/estatus'));
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final List<dynamic> data = decoded is List ? decoded : decoded['data'];
        return data.map((e) => Estatus.fromJson(e)).toList();
      } else {
        throw Exception('Error del servidor: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  static Future<void> crearEstatus(String descripcion) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/estatus'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'descripcion': descripcion}),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Error al crear estatus: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al crear estatus: $e');
    }
  }

  static Future<void> actualizarEstatus(int id, String descripcion) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/estatus/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'descripcion': descripcion}),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Error al actualizar estatus: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al actualizar estatus: $e');
    }
  }

  static Future<void> eliminarEstatus(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/api/estatus/$id'));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Error al eliminar estatus: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al eliminar estatus: $e');
    }
  }
}
