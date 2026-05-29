// ============================================================
// empleado_service.dart
// Service remoto — reemplaza DatabaseHelper + EmpleadoDao
// Habla con la API PHP mediante HTTP (Unidad 4.4)
// ============================================================

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/empleado_model.dart';

class EmpleadoService {
  // ──────────────────────────────────────────────────────────
  // ⚠️  Cambia esta IP por la de tu máquina en la red local.
  //     Ejemplos:
  //       Android emulador  → http://10.0.2.2/flutter_api
  //       Dispositivo físico → http://192.168.X.X/flutter_api
  // ──────────────────────────────────────────────────────────
  static const String baseUrl = "http://10.10.221.83/flutter_api";

  // ── READ ───────────────────────────────────────────────────
  static Future<List<Empleado>> getEmpleados() async {
    try {
      final response = await http
          .get(Uri.parse("$baseUrl/get_empleados.php"))
          .timeout(const Duration(seconds: 10));

      _verificarRespuesta(response);

      final data = json.decode(response.body) as List;
      return data.map((e) => Empleado.fromJson(e)).toList();
    } on http.ClientException catch (e) {
      throw Exception('Sin conexión al servidor: $e');
    } catch (e) {
      rethrow;
    }
  }

  // ── CREATE ─────────────────────────────────────────────────
  static Future<int> insertEmpleado(Empleado empleado) async {
    try {
      final response = await http
          .post(
            Uri.parse("$baseUrl/insert_empleado.php"),
            body: empleado.toJson(),
          )
          .timeout(const Duration(seconds: 10));

      _verificarRespuesta(response);

      final data = json.decode(response.body) as Map<String, dynamic>;
      return data['id_insertado'] as int? ?? -1;
    } on http.ClientException catch (e) {
      throw Exception('Sin conexión al servidor: $e');
    } catch (e) {
      rethrow;
    }
  }

  // ── UPDATE ─────────────────────────────────────────────────
  static Future<void> updateEmpleado(Empleado empleado) async {
    if (empleado.id == null) {
      throw Exception('No se puede actualizar un empleado sin ID.');
    }
    try {
      final response = await http
          .post(
            Uri.parse("$baseUrl/update_empleado.php"),
            body: empleado.toJson(),
          )
          .timeout(const Duration(seconds: 10));

      _verificarRespuesta(response);
    } on http.ClientException catch (e) {
      throw Exception('Sin conexión al servidor: $e');
    } catch (e) {
      rethrow;
    }
  }

  // ── DELETE ─────────────────────────────────────────────────
  static Future<void> deleteEmpleado(int id) async {
    try {
      final response = await http
          .post(
            Uri.parse("$baseUrl/delete_empleado.php"),
            body: {'id': id.toString()},
          )
          .timeout(const Duration(seconds: 10));

      _verificarRespuesta(response);
    } on http.ClientException catch (e) {
      throw Exception('Sin conexión al servidor: $e');
    } catch (e) {
      rethrow;
    }
  }

  // ── Utilidad: lanza excepción si el servidor devuelve error ─
  static void _verificarRespuesta(http.Response response) {
    if (response.statusCode != 200) {
      String mensaje = 'Error del servidor (${response.statusCode})';
      try {
        final body = json.decode(response.body) as Map<String, dynamic>;
        if (body.containsKey('error')) mensaje = body['error'] as String;
      } catch (_) {}
      throw Exception(mensaje);
    }
  }
}
