// ============================================================
// empleado_dao.dart
// DAO — CRUD + búsqueda + transacciones + errores (4.3)
// ============================================================

import 'package:sqflite/sqflite.dart';
import '../models/empleado_model.dart';
import '../database/database_helper.dart';

class EmpleadoDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ════════════════════════════════════════════════════════════
  // CREATE — transacción explícita (4.3 Transacciones)
  // ════════════════════════════════════════════════════════════
  Future<int> insertar(Empleado empleado) async {
    final db = await _dbHelper.database;
    try {
      int nuevoId = -1;
      await db.transaction((txn) async {
        nuevoId = await txn.insert(
          'empleados',
          empleado.toMap()..remove('id'),
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
      });
      return nuevoId;
    } on DatabaseException catch (e) {
      // (4.3 Errores) — errores específicos de SQLite
      if (e.isUniqueConstraintError()) {
        throw Exception('Ya existe un empleado con esos datos.');
      }
      throw Exception('Error al insertar empleado: ${e.result}');
    } catch (e) {
      throw Exception('Error inesperado al insertar: $e');
    }
  }

  // ════════════════════════════════════════════════════════════
  // READ — consultas (4.3 consultas)
  // ════════════════════════════════════════════════════════════

  /// Obtiene todos los empleados ordenados por nombre.
  Future<List<Empleado>> obtenerTodos() async {
    final db = await _dbHelper.database;
    try {
      final resultado = await db.query('empleados', orderBy: 'nombre ASC');
      return resultado.map((map) => Empleado.fromMap(map)).toList();
    } on DatabaseException catch (e) {
      throw Exception('Error al consultar empleados: ${e.result}');
    }
  }

  /// Obtiene un empleado por ID. Lanza excepción si no existe.
  Future<Empleado> obtenerPorId(int id) async {
    final db = await _dbHelper.database;
    try {
      final resultado = await db.query(
        'empleados',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (resultado.isEmpty) {
        throw Exception('No se encontró ningún empleado con id=$id.');
      }
      return Empleado.fromMap(resultado.first);
    } on DatabaseException catch (e) {
      throw Exception('Error al consultar empleado: ${e.result}');
    }
  }

  /// Búsqueda por nombre con LIKE — consulta parametrizada segura.
  /// Evita SQL Injection usando whereArgs. (4.3 consultas)
  Future<List<Empleado>> buscarPorNombre(String texto) async {
    final db = await _dbHelper.database;
    try {
      final resultado = await db.query(
        'empleados',
        where: 'nombre LIKE ?',
        whereArgs: ['%$texto%'],
        orderBy: 'nombre ASC',
      );
      return resultado.map((map) => Empleado.fromMap(map)).toList();
    } on DatabaseException catch (e) {
      throw Exception('Error en búsqueda: ${e.result}');
    }
  }

  /// Resumen general con rawQuery (4.3 consultas)
  Future<Map<String, dynamic>> obtenerResumen() async {
    final db = await _dbHelper.database;
    try {
      final resultado = await db.rawQuery('''
        SELECT
          COUNT(*)       AS total_empleados,
          AVG(salario)   AS salario_promedio,
          MAX(salario)   AS salario_maximo,
          MIN(salario)   AS salario_minimo
        FROM empleados
      ''');
      return resultado.first;
    } on DatabaseException catch (e) {
      throw Exception('Error al obtener resumen: ${e.result}');
    }
  }

  // ════════════════════════════════════════════════════════════
  // UPDATE — transacción + validación de filas afectadas (4.3)
  // ════════════════════════════════════════════════════════════
  Future<int> actualizar(Empleado empleado) async {
    if (empleado.id == null) {
      throw Exception('No se puede actualizar un empleado sin ID.');
    }
    final db = await _dbHelper.database;
    try {
      int filasAfectadas = 0;
      await db.transaction((txn) async {
        filasAfectadas = await txn.update(
          'empleados',
          empleado.toMap(),
          where: 'id = ?',
          whereArgs: [empleado.id],
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
      });
      if (filasAfectadas == 0) {
        throw Exception('No se encontró el empleado con id=${empleado.id}.');
      }
      return filasAfectadas;
    } on DatabaseException catch (e) {
      throw Exception('Error al actualizar empleado: ${e.result}');
    }
  }

  // ════════════════════════════════════════════════════════════
  // DELETE — transacción + verificación (4.3 Transacciones)
  // ════════════════════════════════════════════════════════════
  Future<int> eliminar(int id) async {
    final db = await _dbHelper.database;
    try {
      int filasAfectadas = 0;
      await db.transaction((txn) async {
        filasAfectadas = await txn.delete(
          'empleados',
          where: 'id = ?',
          whereArgs: [id],
        );
      });
      if (filasAfectadas == 0) {
        throw Exception('No se encontró el empleado con id=$id.');
      }
      return filasAfectadas;
    } on DatabaseException catch (e) {
      throw Exception('Error al eliminar empleado: ${e.result}');
    }
  }
}
