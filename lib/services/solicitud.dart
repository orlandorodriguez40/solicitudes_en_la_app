import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:solicitudes_en_la_app/utils/logger.dart';
import '../models/solicitud_model.dart';

class SolicitudDetalle {
  final int id;
  final DateTime fechaSolicitud;
  final String? observacion;
  final String estudiante;
  final String documento;
  final String especialidad;
  final String estatus;

  SolicitudDetalle({
    required this.id,
    required this.fechaSolicitud,
    this.observacion,
    required this.estudiante,
    required this.documento,
    required this.especialidad,
    required this.estatus,
  });

  factory SolicitudDetalle.fromJson(Map<String, dynamic> json) {
    return SolicitudDetalle(
      id: json['id'],
      fechaSolicitud: DateTime.parse(json['fecha_solicitud']),
      observacion: json['observacion']?.toString(),
      estudiante: json['estudiante']?.toString() ?? '',
      documento: json['documento']?.toString() ?? '',
      especialidad: json['especialidad']?.toString() ?? '',
      estatus: json['estatus']?.toString() ?? '',
    );
  }
}

class SolicitudService {
  static const String baseUrl =
      'https://solicitudes-backend-sfg7.onrender.com/api/solicitud';

  // ✅ Nuevo método para pantalla de consulta
  static Future<List<SolicitudModel>> obtenerSolicitudes() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final List<dynamic> data = decoded is List ? decoded : decoded['data'];
        return data.map((e) => SolicitudModel.fromJson(e)).toList();
      } else {
        throw Exception('❌ Error del servidor: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('❌ Error de conexión: $e');
    }
  }

  static Future<List<SolicitudDetalle>> fetchSolicitudes() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final List<dynamic> data = decoded is List ? decoded : decoded['data'];
        return data.map((e) => SolicitudDetalle.fromJson(e)).toList();
      } else {
        throw Exception('❌ Error del servidor: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('❌ Error de conexión: $e');
    }
  }

  static Future<void> crearSolicitud({
    required String estudiante,
    required String documento,
    required String especialidad,
    required String estatus,
    String? observacion,
    required String fecha,
  }) async {
    final body = {
      'estudiante_id': int.parse(estudiante),
      'documento_id': int.parse(documento),
      'especialidad_id': int.parse(especialidad),
      'estatus_id': int.parse(estatus),
      'observacion': observacion,
      'fecha_solicitud': fecha.replaceAll('–', '-'),
    };

    logger.i('📤 Enviando solicitud con:');
    logger.d(jsonEncode(body));

    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        logger.e('❌ Respuesta del backend: ${response.body}');
        throw Exception('❌ Error al crear solicitud: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('❌ Error al crear solicitud: $e');
    }
  }

  static Future<void> actualizarSolicitud({
    required int id,
    required String estudiante,
    required String documento,
    required String especialidad,
    required String estatus,
    String? observacion,
    required String fecha,
  }) async {
    final body = {
      'estudiante_id': int.parse(estudiante),
      'documento_id': int.parse(documento),
      'especialidad_id': int.parse(especialidad),
      'estatus_id': int.parse(estatus),
      'observacion': observacion,
      'fecha_solicitud': fecha.replaceAll('–', '-'),
    };

    logger.i('📤 Actualizando solicitud con:');
    logger.d(jsonEncode(body));

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        logger.e('❌ Respuesta del backend: ${response.body}');
        throw Exception(
          '❌ Error al actualizar solicitud: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('❌ Error al actualizar solicitud: $e');
    }
  }

  static Future<void> eliminarSolicitud(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/$id'));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          '❌ Error al eliminar solicitud: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('❌ Error al eliminar solicitud: $e');
    }
  }
}
