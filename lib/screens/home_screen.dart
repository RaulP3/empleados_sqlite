// ============================================================
// home_screen.dart
// Pantalla principal — ListView + búsqueda + resumen
// ============================================================

import 'package:flutter/material.dart';
import '../models/empleado_model.dart';
import '../repository/empleado_repository.dart';
import 'form_screen.dart';
import 'xml_json_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final EmpleadoRepository _repo = EmpleadoRepository();
  final TextEditingController _searchCtrl = TextEditingController();

  List<Empleado> _empleados = [];
  Map<String, dynamic> _resumen = {};
  bool _cargando = true;
  String? _errorGlobal;

  @override
  void initState() {
    super.initState();
    _cargarEmpleados();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── Carga con manejo de errores (4.3 Errores) ───────────────
  Future<void> _cargarEmpleados({String busqueda = ''}) async {
    setState(() {
      _cargando = true;
      _errorGlobal = null;
    });
    try {
      final empleados = busqueda.isEmpty
          ? await _repo.obtenerEmpleados()
          : await _repo.buscarEmpleados(busqueda);
      final resumen = await _repo.resumenEmpleados();
      setState(() {
        _empleados = empleados;
        _resumen = resumen;
        _cargando = false;
      });
    } catch (e) {
      setState(() {
        _errorGlobal = e.toString().replaceFirst('Exception: ', '');
        _cargando = false;
      });
    }
  }

  Future<void> _eliminar(Empleado empleado) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar empleado'),
        content: Text('¿Seguro que deseas eliminar a "${empleado.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await _repo.eliminarEmpleado(empleado.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ "${empleado.nombre}" eliminado correctamente.'),
            backgroundColor: Colors.green.shade700,
          ),
        );
      }
      _cargarEmpleados(busqueda: _searchCtrl.text);
    } catch (e) {
      if (mounted) {
        _mostrarError(e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('❌ $mensaje'),
        backgroundColor: Colors.red.shade700,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _irAFormulario({Empleado? empleado}) async {
    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FormScreen(empleado: empleado)),
    );
    if (resultado == true) {
      _cargarEmpleados(busqueda: _searchCtrl.text);
    }
  }

  // ── UI ──────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('👥 Gestión de Empleados'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Recargar',
            onPressed: () => _cargarEmpleados(busqueda: _searchCtrl.text),
          ),
          IconButton(
            icon: const Icon(Icons.insert_drive_file_outlined),
            tooltip: 'XML y JSON',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const XmlJsonScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildResumen(),
          _buildBuscador(),
          if (_errorGlobal != null) _buildErrorBanner(_errorGlobal!),
          Expanded(child: _buildLista()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _irAFormulario(),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add),
        label: const Text('Nuevo'),
      ),
    );
  }

  Widget _buildResumen() {
    final total = _resumen['total_empleados'] ?? 0;
    final promedio =
        (_resumen['salario_promedio'] as num?)?.toStringAsFixed(2) ?? '0.00';
    final maximo =
        (_resumen['salario_maximo'] as num?)?.toStringAsFixed(2) ?? '0.00';

    return Container(
      color: Colors.teal.shade50,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _stat('Empleados', '$total'),
          _stat('Salario prom.', '\$$promedio'),
          _stat('Salario máx.', '\$$maximo'),
        ],
      ),
    );
  }

  Widget _stat(String label, String valor) => Column(
    children: [
      Text(
        valor,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: Colors.teal,
        ),
      ),
      Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
    ],
  );

  Widget _buildBuscador() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        controller: _searchCtrl,
        decoration: InputDecoration(
          hintText: 'Buscar por nombre…',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchCtrl.clear();
                    _cargarEmpleados();
                  },
                )
              : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.white,
        ),
        onChanged: (v) => _cargarEmpleados(busqueda: v),
      ),
    );
  }

  Widget _buildErrorBanner(String mensaje) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.red.shade50,
      border: Border.all(color: Colors.red.shade300),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        const Icon(Icons.error_outline, color: Colors.red),
        const SizedBox(width: 8),
        Expanded(
          child: Text(mensaje, style: const TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );

  Widget _buildLista() {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_empleados.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              'No hay empleados registrados',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 80),
      itemCount: _empleados.length,
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemBuilder: (_, i) => _buildCard(_empleados[i]),
    );
  }

  Widget _buildCard(Empleado emp) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: Colors.teal.shade100,
          child: Text(
            emp.nombre.isNotEmpty ? emp.nombre[0].toUpperCase() : '?',
            style: const TextStyle(
              color: Colors.teal,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          emp.nombre,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emp.puesto, style: TextStyle(color: Colors.teal.shade700)),
            const SizedBox(height: 4),
            Row(
              children: [
                _chip('${emp.edad} años', Colors.blueGrey),
                const SizedBox(width: 6),
                _chip('\$${emp.salario.toStringAsFixed(2)}', Colors.green),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.teal),
              tooltip: 'Editar',
              onPressed: () => _irAFormulario(empleado: emp),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              tooltip: 'Eliminar',
              onPressed: () => _eliminar(emp),
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  Widget _chip(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: color.withOpacity(0.15),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
    ),
  );
}
