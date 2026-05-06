# 👥 Empleados SQLite — Gestión Local de Empleados

Aplicación móvil desarrollada en Flutter que implementa persistencia de datos local mediante SQLite, con operaciones CRUD completas, búsqueda en tiempo real y una arquitectura limpia basada en el patrón Model + DAO + Repository.
---

## 📋 Tabla de Contenidos

- [Descripción](#-descripción)
- [Tecnologías](#-tecnologías)
- [Arquitectura](#-arquitectura)
- [Estructura del Proyecto](#-estructura-del-proyecto)
- [Funcionalidades](#-funcionalidades)
- [Instalación y Ejecución](#-instalación-y-ejecución)
- [Capturas de Pantalla](#-capturas-de-pantalla)
- [Autor](#-autor)

---

## 📖 Descripción

Este proyecto es una aplicación Flutter que gestiona un registro de empleados utilizando **SQLite como base de datos local**. Implementa operaciones CRUD completas sobre los datos de cada empleado (nombre, edad, puesto y salario), con validaciones en múltiples capas, transacciones atómicas y manejo de errores visible al usuario.

El proyecto fue desarrollado como parte del tema **4.3 — Persistencia de datos local**, aplicando los conceptos de:
- CRUD con consultas parametrizadas y validaciones
- Transacciones para garantizar la integridad de los datos
- Manejo de errores con `DatabaseException`

---

## 🛠️ Tecnologías

| Tecnología | Versión | Uso |
|---|---|---|
| **Flutter** | 3.x | Framework principal de UI multiplataforma |
| **Dart** | 3.x | Lenguaje de programación |
| **sqflite** | ^2.3.0 | Plugin de SQLite para Flutter |
| **path** | ^1.9.0 | Manejo de rutas para localizar la base de datos |

### Dependencias en `pubspec.yaml`

```yaml
dependencies:
  flutter:
    sdk: flutter
  sqflite: ^2.3.0
  path: ^1.9.0
```

---

## 🏗️ Arquitectura

El proyecto sigue una arquitectura en capas basada en el patrón **Model + DAO + Repository**:

```
┌─────────────────────────────────┐
│          UI Layer               │  ← Widgets, Screens, ListView
├─────────────────────────────────┤
│       Repository Layer          │  ← Validaciones + lógica de negocio
├─────────────────────────────────┤
│          DAO Layer              │  ← Consultas SQL, transacciones, errores
├─────────────────────────────────┤
│       Database Helper           │  ← Inicialización y configuración
├─────────────────────────────────┤
│        SQLite (Local)           │  ← Almacenamiento persistente
└─────────────────────────────────┘
```

**Flujo de datos:**
1. La UI solicita una operación (ej. registrar un empleado).
2. El **Repository** valida el modelo antes de continuar.
3. El **DAO** ejecuta la operación dentro de una **transacción SQLite**.
4. Si ocurre un error, se captura con `DatabaseException` y se propaga a la UI.
5. La UI muestra el resultado o el mensaje de error al usuario.

---

## 📁 Estructura del Proyecto

```
empleados_sqlite/
│
├── pubspec.yaml
│
└── lib/
    ├── main.dart
    │
    ├── models/
    │   └── empleado_model.dart       # Clase Empleado + toMap/fromMap + validate()
    │
    ├── database/
    │   └── database_helper.dart      # Singleton, apertura de BD, creación de tabla
    │
    ├── dao/
    │   └── empleado_dao.dart         # CRUD + búsqueda + transacciones + errores
    │
    ├── repository/
    │   └── empleado_repository.dart  # Validación + llamadas al DAO
    │
    └── screens/
        ├── home_screen.dart          # Lista de empleados + búsqueda + resumen
        └── form_screen.dart          # Formulario reutilizable (crear y editar)
```

---

## ✅ Funcionalidades

### CRUD Completo

| Operación | Descripción |
|---|---|
| ➕ **Crear** | Registrar un nuevo empleado con nombre, edad, puesto y salario |
| 📄 **Leer** | Listar todos los empleados en un `ListView` ordenado por nombre |
| ✏️ **Actualizar** | Editar los datos de un empleado existente |
| 🗑️ **Eliminar** | Borrar un empleado con diálogo de confirmación |

### 4.3 CRUD — Consultas y Validaciones

- Validaciones en el **modelo** (`validate()`) y en el **formulario** (widget validators)
- Búsqueda por nombre en tiempo real con `LIKE` parametrizado (previene SQL Injection)
- Consulta `rawQuery` para resumen estadístico: total de empleados, salario promedio y máximo
- Validación de filas afectadas en UPDATE y DELETE

### 4.3 Errores y Transacciones

- Todas las operaciones de escritura (INSERT, UPDATE, DELETE) se ejecutan dentro de `db.transaction()`
- Captura de `DatabaseException` con mensajes de error específicos
- Rollback automático si una operación dentro de una transacción falla
- Errores visibles al usuario mediante `SnackBar` y banners en pantalla
- `PRAGMA foreign_keys = ON` habilitado en la configuración de la BD

---
