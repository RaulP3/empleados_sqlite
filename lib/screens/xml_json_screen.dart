// ============================================================
// xml_json_screen.dart
// Pantalla de demostración de lectura y escritura XML y JSON
// ============================================================

import 'package:flutter/material.dart';
import '../models/empleado_model.dart';
import '../repository/empleado_repository.dart';
import '../services/xml_json_service.dart';

class XmlJsonScreen extends StatefulWidget {
  const XmlJsonScreen({super.key});

  @override
  State<XmlJsonScreen> createState() => _XmlJsonScreenState();
}

class _XmlJsonScreenState extends State<XmlJsonScreen>
    with SingleTickerProviderStateMixin {
  final EmpleadoRepository _repo = EmpleadoRepository();
  late TabController _tabController;

  List<Empleado> _empleadosJson = [];
  List<Empleado> _empleadosXml = [];
  String _rutaJson = '';
  String _rutaXml = '';
  bool _cargando = false;
  String? _mensaje;
  bool _esError = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _mostrarMensaje(String texto, {bool error = false}) {
    setState(() {
      _mensaje = texto;
      _esError = error;
    });
  }

  // ── Exportar JSON ──────────────────────────────────────────
  Future<void> _exportarJson() async {
    setState(() => _cargando = true);
    try {
      final empleados = await _repo.obtenerEmpleados();
      if (empleados.isEmpty) {
        _mostrarMensaje('No hay empleados para exportar.', error: true);
        return;
      }
      final ruta = await XmlJsonService.escribirJson(empleados);
      setState(() => _rutaJson = ruta);
      _mostrarMensaje('✅ JSON exportado correctamente.');
    } catch (e) {
      _mostrarMensaje(
        '❌ ${e.toString().replaceFirst("Exception: ", "")}',
        error: true,
      );
    } finally {
      setState(() => _cargando = false);
    }
  }

  // ── Leer JSON ──────────────────────────────────────────────
  Future<void> _leerJson() async {
    setState(() => _cargando = true);
    try {
      final empleados = await XmlJsonService.leerJson();
      setState(() => _empleadosJson = empleados);
      _mostrarMensaje('✅ JSON leído: ${empleados.length} empleados.');
    } catch (e) {
      _mostrarMensaje(
        '❌ ${e.toString().replaceFirst("Exception: ", "")}',
        error: true,
      );
    } finally {
      setState(() => _cargando = false);
    }
  }

  // ── Exportar XML ───────────────────────────────────────────
  Future<void> _exportarXml() async {
    setState(() => _cargando = true);
    try {
      final empleados = await _repo.obtenerEmpleados();
      if (empleados.isEmpty) {
        _mostrarMensaje('No hay empleados para exportar.', error: true);
        return;
      }
      final ruta = await XmlJsonService.escribirXml(empleados);
      setState(() => _rutaXml = ruta);
      _mostrarMensaje('✅ XML exportado correctamente.');
    } catch (e) {
      _mostrarMensaje(
        '❌ ${e.toString().replaceFirst("Exception: ", "")}',
        error: true,
      );
    } finally {
      setState(() => _cargando = false);
    }
  }

  // ── Leer XML ───────────────────────────────────────────────
  Future<void> _leerXml() async {
    setState(() => _cargando = true);
    try {
      final empleados = await XmlJsonService.leerXml();
      setState(() => _empleadosXml = empleados);
      _mostrarMensaje('✅ XML leído: ${empleados.length} empleados.');
    } catch (e) {
      _mostrarMensaje(
        '❌ ${e.toString().replaceFirst("Exception: ", "")}',
        error: true,
      );
    } finally {
      setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📄 XML y JSON'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.data_object), text: 'JSON'),
            Tab(icon: Icon(Icons.code), text: 'XML'),
          ],
        ),
      ),
      body: Column(
        children: [
          if (_mensaje != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _esError ? Colors.red.shade50 : Colors.green.shade50,
                border: Border.all(
                  color: _esError ? Colors.red.shade300 : Colors.green.shade300,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _mensaje!,
                style: TextStyle(
                  color: _esError ? Colors.red : Colors.green.shade800,
                ),
              ),
            ),
          if (_cargando) const LinearProgressIndicator(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTab(
                  color: Colors.deepPurple,
                  formato: 'JSON',
                  ruta: _rutaJson,
                  empleados: _empleadosJson,
                  onExportar: _exportarJson,
                  onLeer: _leerJson,
                ),
                _buildTab(
                  color: Colors.deepOrange,
                  formato: 'XML',
                  ruta: _rutaXml,
                  empleados: _empleadosXml,
                  onExportar: _exportarXml,
                  onLeer: _leerXml,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab({
    required Color color,
    required String formato,
    required String ruta,
    required List<Empleado> empleados,
    required VoidCallback onExportar,
    required VoidCallback onLeer,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _cargando ? null : onExportar,
                  style: FilledButton.styleFrom(backgroundColor: color),
                  icon: const Icon(Icons.upload_file),
                  label: Text('Exportar $formato'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _cargando ? null : onLeer,
                  style: FilledButton.styleFrom(
                    backgroundColor: color.withOpacity(0.7),
                  ),
                  icon: const Icon(Icons.download),
                  label: Text('Leer $formato'),
                ),
              ),
            ],
          ),
          if (ruta.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '📁 $ruta',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (empleados.isNotEmpty) ...[
            Text(
              'Datos leídos desde el archivo $formato:',
              style: TextStyle(fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                itemCount: empleados.length,
                separatorBuilder: (_, __) => const SizedBox(height: 6),
                itemBuilder: (_, i) {
                  final e = empleados[i];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: color.withOpacity(0.15),
                        child: Text(
                          e.nombre[0].toUpperCase(),
                          style: TextStyle(color: color),
                        ),
                      ),
                      title: Text(e.nombre),
                      subtitle: Text('${e.puesto} · ${e.edad} años'),
                      trailing: Text(
                        '\$${e.salario.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ] else
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.insert_drive_file_outlined,
                      size: 64,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Exporta primero y luego lee el archivo $formato',
                      style: const TextStyle(color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
