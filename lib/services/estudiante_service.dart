import 'package:logger/logger.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class Estudiante {
  final int id;
  final String nombres;
  final String cedula;

  Estudiante({required this.id, required this.nombres, required this.cedula});

  factory Estudiante.fromJson(Map<String, dynamic> json) {
    return Estudiante(
      id: json['id'],
      nombres: json['nombres'],
      cedula: json['cedula'],
    );
  }
}

class EstudianteService {
  static const String baseUrl =
      'https://solicitudes-backend-sfg7.onrender.com/api/estudiante';

  static final Logger logger = Logger();

  static Future<List<Estudiante>> fetchEstudiantes() async {
    try {
      final url = Uri.parse(baseUrl);
      logger.i('GET → $url');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => Estudiante.fromJson(e)).toList();
      } else {
        logger.e('❌ Error del servidor: ${response.statusCode}');
        throw Exception('❌ Error del servidor: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('❌ Error de conexión o formato: $e');
      throw Exception('❌ Error de conexión o formato: $e');
    }
  }

  static Future<void> crearEstudiante(String nombres, String cedula) async {
    try {
      final url = Uri.parse(baseUrl);
      logger.i('POST → $url');
      logger.i('Body → nombres: $nombres, cedula: $cedula');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'nombres': nombres, 'cedula': cedula}),
      );

      logger.i('Respuesta → ${response.statusCode}');
      logger.i('Body → ${response.body}');

      if (response.statusCode < 200 || response.statusCode >= 300) {
        logger.e('❌ Error al crear estudiante: ${response.statusCode}');
        throw Exception('❌ Error al crear estudiante: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('❌ Error al crear estudiante: $e');
      throw Exception('❌ Error al crear estudiante: $e');
    }
  }

  static Future<void> actualizarEstudiante(
    int id,
    String nombres,
    String cedula,
  ) async {
    try {
      final url = Uri.parse('$baseUrl/$id');
      logger.i('PUT → $url');
      logger.i('Body → nombres: $nombres, cedula: $cedula');

      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'nombres': nombres, 'cedula': cedula}),
      );

      logger.i('Respuesta → ${response.statusCode}');
      logger.i('Body → ${response.body}');

      if (response.statusCode < 200 || response.statusCode >= 300) {
        logger.e('❌ Error al actualizar estudiante: ${response.statusCode}');
        throw Exception(
          '❌ Error al actualizar estudiante: ${response.statusCode}',
        );
      }
    } catch (e) {
      logger.e('❌ Error al actualizar estudiante: $e');
      throw Exception('❌ Error al actualizar estudiante: $e');
    }
  }

  static Future<void> eliminarEstudiante(int id) async {
    try {
      final url = Uri.parse('$baseUrl/$id');
      logger.i('DELETE → $url');

      final response = await http.delete(url);

      logger.i('Respuesta → ${response.statusCode}');
      logger.i('Body → ${response.body}');

      if (response.statusCode < 200 || response.statusCode >= 300) {
        logger.e('❌ Error al eliminar estudiante: ${response.statusCode}');
        throw Exception(
          '❌ Error al eliminar estudiante: ${response.statusCode}',
        );
      }
    } catch (e) {
      logger.e('❌ Error al eliminar estudiante: $e');
      throw Exception('❌ Error al eliminar estudiante: $e');
    }
  }
}
