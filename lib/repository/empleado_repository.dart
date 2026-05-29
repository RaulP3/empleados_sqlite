// ============================================================
// empleado_repository.dart
// Repository remoto — valida antes de llamar al Service
// Mantiene la misma interfaz que el repository de SQLite
// para que HomeScreen y FormScreen cambien lo mínimo.
// ============================================================

import '../models/empleado_model.dart';
import '../services/empleado_service.dart';

class EmpleadoRepository {
  // ── CREATE ─────────────────────────────────────────────────
  Future<int> crearEmpleado(Empleado empleado) async {
    final error = empleado.validate();
    if (error != null) throw Exception(error);
    return await EmpleadoService.insertEmpleado(empleado);
  }

  // ── READ ───────────────────────────────────────────────────
  Future<List<Empleado>> obtenerEmpleados() =>
      EmpleadoService.getEmpleados();

  /// Filtra localmente después de obtener todos.
  /// (La API no tiene endpoint de búsqueda; se puede agregar después.)
  Future<List<Empleado>> buscarEmpleados(String texto) async {
    final todos = await EmpleadoService.getEmpleados();
    if (texto.trim().isEmpty) return todos;
    final lower = texto.trim().toLowerCase();
    return todos
        .where((e) => e.nombre.toLowerCase().contains(lower))
        .toList();
  }

  /// Resumen calculado en cliente (equivalente al rawQuery de SQLite).
  Future<Map<String, dynamic>> resumenEmpleados() async {
    final todos = await EmpleadoService.getEmpleados();
    if (todos.isEmpty) {
      return {
        'total_empleados': 0,
        'salario_promedio': 0.0,
        'salario_maximo': 0.0,
        'salario_minimo': 0.0,
      };
    }
    final salarios = todos.map((e) => e.salario).toList();
    final suma = salarios.reduce((a, b) => a + b);
    salarios.sort();
    return {
      'total_empleados': todos.length,
      'salario_promedio': suma / todos.length,
      'salario_maximo': salarios.last,
      'salario_minimo': salarios.first,
    };
  }

  // ── UPDATE ─────────────────────────────────────────────────
  Future<void> actualizarEmpleado(Empleado empleado) async {
    final error = empleado.validate();
    if (error != null) throw Exception(error);
    await EmpleadoService.updateEmpleado(empleado);
  }

  // ── DELETE ─────────────────────────────────────────────────
  Future<void> eliminarEmpleado(int id) =>
      EmpleadoService.deleteEmpleado(id);
}
