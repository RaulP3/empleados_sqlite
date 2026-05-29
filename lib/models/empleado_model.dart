// ============================================================
// empleado_model.dart
// Modelo de datos — igual que en SQLite pero con
// toJson / fromJson en lugar de toMap / fromMap (Unidad 4.4)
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

  // ── Serialización para la API (JSON) ───────────────────────
  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre': nombre,
        'edad': edad.toString(),
        'puesto': puesto,
        'salario': salario.toString(),
      };

  factory Empleado.fromJson(Map<String, dynamic> json) {
    return Empleado(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      nombre: json['nombre'] as String,
      edad: json['edad'] is int
          ? json['edad']
          : int.tryParse('${json['edad']}') ?? 0,
      puesto: json['puesto'] as String,
      salario: json['salario'] is double
          ? json['salario']
          : double.tryParse('${json['salario']}') ?? 0.0,
    );
  }

  // ── Validaciones (reutilizadas del proyecto SQLite) ────────
  String? validate() {
    if (nombre.trim().isEmpty) return 'El nombre no puede estar vacío.';
    if (nombre.trim().length < 2) return 'El nombre debe tener al menos 2 caracteres.';
    if (nombre.trim().length > 100) return 'El nombre no puede superar 100 caracteres.';
    if (edad < 18) return 'El empleado debe ser mayor de edad (mínimo 18 años).';
    if (edad > 100) return 'La edad ingresada no es válida.';
    if (puesto.trim().isEmpty) return 'El puesto no puede estar vacío.';
    if (puesto.trim().length > 100) return 'El puesto no puede superar 100 caracteres.';
    if (salario < 0) return 'El salario no puede ser negativo.';
    if (salario > 9999999.99) return 'El salario excede el límite permitido.';
    return null;
  }

  @override
  String toString() =>
      'Empleado(id: $id, nombre: $nombre, edad: $edad, puesto: $puesto, salario: $salario)';
}
