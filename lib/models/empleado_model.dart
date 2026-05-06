// ============================================================
// empleado_model.dart
// Modelo de datos con validaciones (4.3 CRUD - validaciones)
// ============================================================

class Empleado {
  final int? id;
  final String nombre;
  final int edad;
  final String puesto;
  final double salario;

  Empleado({
    this.id,
    required this.nombre,
    required this.edad,
    required this.puesto,
    required this.salario,
  });

  // ── Serialización ──────────────────────────────────────────
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'edad': edad,
      'puesto': puesto,
      'salario': salario,
    };
  }

  factory Empleado.fromMap(Map<String, dynamic> map) {
    return Empleado(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      edad: map['edad'] as int,
      puesto: map['puesto'] as String,
      salario: (map['salario'] as num).toDouble(),
    );
  }

  // ── Validaciones (4.3 CRUD - validaciones) ─────────────────
  /// Devuelve null si el modelo es válido, o un mensaje de error.
  String? validate() {
    if (nombre.trim().isEmpty) {
      return 'El nombre no puede estar vacío.';
    }
    if (nombre.trim().length < 2) {
      return 'El nombre debe tener al menos 2 caracteres.';
    }
    if (nombre.trim().length > 100) {
      return 'El nombre no puede superar 100 caracteres.';
    }
    if (edad < 18) {
      return 'El empleado debe ser mayor de edad (mínimo 18 años).';
    }
    if (edad > 100) {
      return 'La edad ingresada no es válida.';
    }
    if (puesto.trim().isEmpty) {
      return 'El puesto no puede estar vacío.';
    }
    if (puesto.trim().length > 100) {
      return 'El puesto no puede superar 100 caracteres.';
    }
    if (salario < 0) {
      return 'El salario no puede ser negativo.';
    }
    if (salario > 9999999.99) {
      return 'El salario excede el límite permitido.';
    }
    return null; // válido
  }

  @override
  String toString() =>
      'Empleado(id: $id, nombre: $nombre, edad: $edad, puesto: $puesto, salario: $salario)';
}
