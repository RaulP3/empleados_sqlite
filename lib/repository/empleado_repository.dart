// ============================================================
// empleado_repository.dart
// Repository — valida antes de llamar al DAO (4.3)
// ============================================================

import '../models/empleado_model.dart';
import '../dao/empleado_dao.dart';

class EmpleadoRepository {
  final EmpleadoDao _dao = EmpleadoDao();

  // ── CREATE ──────────────────────────────────────────────────
  Future<int> crearEmpleado(Empleado empleado) async {
    final error = empleado.validate();
    if (error != null) throw Exception(error);
    return await _dao.insertar(empleado);
  }

  // ── READ ────────────────────────────────────────────────────
  Future<List<Empleado>> obtenerEmpleados() => _dao.obtenerTodos();

  Future<Empleado> obtenerEmpleadoPorId(int id) => _dao.obtenerPorId(id);

  Future<List<Empleado>> buscarEmpleados(String texto) {
    if (texto.trim().isEmpty) return _dao.obtenerTodos();
    return _dao.buscarPorNombre(texto.trim());
  }

  Future<Map<String, dynamic>> resumenEmpleados() => _dao.obtenerResumen();

  // ── UPDATE ──────────────────────────────────────────────────
  Future<int> actualizarEmpleado(Empleado empleado) async {
    final error = empleado.validate();
    if (error != null) throw Exception(error);
    return await _dao.actualizar(empleado);
  }

  // ── DELETE ──────────────────────────────────────────────────
  Future<int> eliminarEmpleado(int id) => _dao.eliminar(id);
}
