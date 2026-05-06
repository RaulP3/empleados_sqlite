// ============================================================
// database_helper.dart
// Inicialización de la BD — Transacciones y errores (4.3)
// ============================================================

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // ── Singleton ───────────────────────────────────────────────
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('empleados.db');
    return _database!;
  }

  // ── Inicialización ──────────────────────────────────────────
  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onConfigure: _onConfigure,
    );
  }

  /// Habilita las foreign keys en SQLite
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  /// Crea la tabla dentro de una transacción (4.3 Transacciones)
  Future<void> _createDB(Database db, int version) async {
    await db.transaction((txn) async {
      await txn.execute('''
        CREATE TABLE empleados (
          id      INTEGER PRIMARY KEY AUTOINCREMENT,
          nombre  TEXT    NOT NULL,
          edad    INTEGER NOT NULL CHECK(edad >= 18),
          puesto  TEXT    NOT NULL,
          salario REAL    NOT NULL CHECK(salario >= 0)
        )
      ''');
    });
  }

  // ── Cerrar conexión ─────────────────────────────────────────
  Future<void> close() async {
    final db = await instance.database;
    db.close();
    _database = null;
  }
}
