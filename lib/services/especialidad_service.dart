import 'dart:convert';
import 'package:http/http.dart' as http;

class Especialidad {
  final int id;
  final String descripcion;

  Especialidad({required this.id, required this.descripcion});

  factory Especialidad.fromJson(Map<String, dynamic> json) {
    return Especialidad(id: json['id'], descripcion: json['descripcion']);
  }
}

class EspecialidadService {
  static const String baseUrl = 'https://solicitudes-backend-sfg7.onrender.com';

  static Future<List<Especialidad>> fetchEspecialidades() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/especialidad'));
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final List<dynamic> data = decoded is List ? decoded : decoded['data'];
        return data.map((e) => Especialidad.fromJson(e)).toList();
      } else {
        throw Exception('Error del servidor: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  static Future<void> crearEspecialidad(String descripcion) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/especialidad'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'descripcion': descripcion}),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Error al crear especialidad: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al crear especialidad: $e');
    }
  }

  static Future<void> actualizarEspecialidad(int id, String descripcion) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/especialidad/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'descripcion': descripcion}),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'Error al actualizar especialidad: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error al actualizar especialidad: $e');
    }
  }

  static Future<void> eliminarEspecialidad(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/especialidad/$id'),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'Error al eliminar especialidad: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error al eliminar especialidad: $e');
    }
  }
}
