import 'dart:convert';
import 'package:http/http.dart' as http;

class Estadistica {
  final String categoria;
  final int cantidad;

  Estadistica({required this.categoria, required this.cantidad});

  factory Estadistica.fromJson(Map<String, dynamic> json) {
    return Estadistica(
      categoria: json['categoria'].toString(),
      cantidad: int.tryParse(json['cantidad'].toString()) ?? 0,
    );
  }
}

class EstadisticaService {
  static const String baseUrl = 'https://solicitudes-backend-sfg7.onrender.com';

  static Future<List<Estadistica>> fetchEstadisticas() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/estadistica'));

      final contentType = response.headers['content-type'] ?? '';
      final body = response.body;

      // Verifica que el contenido sea JSON
      if (!contentType.contains('application/json')) {
        throw Exception('❌ El servidor no devolvió JSON válido:\n$body');
      }

      dynamic decoded;
      try {
        decoded = json.decode(body);
      } catch (e) {
        throw Exception('❌ Error al decodificar JSON:\n$body');
      }

      if (decoded is List) {
        return decoded.map((e) => Estadistica.fromJson(e)).toList();
      } else if (decoded is Map && decoded['data'] is List) {
        return (decoded['data'] as List)
            .map((e) => Estadistica.fromJson(e))
            .toList();
      } else {
        throw Exception('⚠️ Formato inesperado en estadísticas:\n$decoded');
      }
    } catch (e) {
      throw Exception('❌ Error de conexión o formato: $e');
    }
  }
}
