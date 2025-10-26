import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/estadistica_model.dart';

class EstadisticasService {
  final String baseUrl = AppConfig.endpoint('api/estadistica');

  // 📊 Obtener resumen en tiempo real
  Future<Map<String, dynamic>> getResumen() async {
    final url = '$baseUrl/resumen';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al obtener resumen');
    }
  }

  // 📋 Obtener todas las estadísticas guardadas
  Future<List<Estadistica>> getAll() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => Estadistica.fromJson(e)).toList();
    } else {
      throw Exception('Error al listar estadísticas');
    }
  }

  // 🔍 Obtener una estadística por ID
  Future<Estadistica> getById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));
    if (response.statusCode == 200) {
      return Estadistica.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Estadística no encontrada');
    }
  }

  // 🆕 Crear una estadística
  Future<Estadistica> create(Estadistica estadistica) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(estadistica.toJson()),
    );
    if (response.statusCode == 201) {
      return Estadistica.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Error al crear estadística');
    }
  }

  // ✏️ Actualizar una estadística
  Future<Estadistica> update(int id, Estadistica estadistica) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(estadistica.toJson()),
    );
    if (response.statusCode == 200) {
      return Estadistica.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Error al actualizar estadística');
    }
  }

  // 🗑️ Eliminar una estadística
  Future<void> delete(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    if (response.statusCode != 204) {
      throw Exception('Error al eliminar estadística');
    }
  }
}
