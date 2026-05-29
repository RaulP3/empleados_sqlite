// ============================================================
// xml_json_service.dart
// Servicio de lectura y escritura de archivos JSON y XML
// ============================================================

import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/empleado_model.dart';

class XmlJsonService {
  // ── Rutas de archivos ──────────────────────────────────────
  static Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  static Future<File> get _jsonFile async {
    final path = await _localPath;
    return File('$path/empleados.json');
  }

  static Future<File> get _xmlFile async {
    final path = await _localPath;
    return File('$path/empleados.xml');
  }

  // ── JSON — Escribir ────────────────────────────────────────
  static Future<String> escribirJson(List<Empleado> empleados) async {
    final file = await _jsonFile;
    final data = empleados.map((e) => e.toMap()).toList();
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(data),
    );
    return file.path;
  }

  // ── JSON — Leer ────────────────────────────────────────────
  static Future<List<Empleado>> leerJson() async {
    final file = await _jsonFile;
    if (!await file.exists()) throw Exception('No existe el archivo JSON.');
    final contenido = await file.readAsString();
    final data = json.decode(contenido) as List;
    return data.map((e) => Empleado.fromMap(e)).toList();
  }

  // ── XML — Escribir ─────────────────────────────────────────
  static Future<String> escribirXml(List<Empleado> empleados) async {
    final file = await _xmlFile;
    final buffer = StringBuffer();
    buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
    buffer.writeln('<empleados>');
    for (final e in empleados) {
      buffer.writeln('  <empleado>');
      buffer.writeln('    <id>${e.id}</id>');
      buffer.writeln('    <nombre>${e.nombre}</nombre>');
      buffer.writeln('    <edad>${e.edad}</edad>');
      buffer.writeln('    <puesto>${e.puesto}</puesto>');
      buffer.writeln('    <salario>${e.salario}</salario>');
      buffer.writeln('  </empleado>');
    }
    buffer.writeln('</empleados>');
    await file.writeAsString(buffer.toString());
    return file.path;
  }

  // ── XML — Leer (parser manual) ─────────────────────────────
  static Future<List<Empleado>> leerXml() async {
    final file = await _xmlFile;
    if (!await file.exists()) throw Exception('No existe el archivo XML.');
    final contenido = await file.readAsString();
    final empleados = <Empleado>[];

    final bloques = RegExp(r'<empleado>(.*?)<\/empleado>', dotAll: true)
        .allMatches(contenido);

    for (final bloque in bloques) {
      final texto = bloque.group(1)!;
      empleados.add(Empleado(
        id:      int.tryParse(_extraer(texto, 'id')),
        nombre:  _extraer(texto, 'nombre'),
        edad:    int.tryParse(_extraer(texto, 'edad')) ?? 0,
        puesto:  _extraer(texto, 'puesto'),
        salario: double.tryParse(_extraer(texto, 'salario')) ?? 0,
      ));
    }
    return empleados;
  }

  static String _extraer(String xml, String tag) {
    final match = RegExp('<$tag>(.*?)<\/$tag>').firstMatch(xml);
    return match?.group(1)?.trim() ?? '';
  }
}