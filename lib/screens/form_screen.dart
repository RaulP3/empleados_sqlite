// ============================================================
// form_screen.dart
// Formulario reutilizable — Crear y Editar empleados
// Validaciones visibles al usuario (4.3 validaciones)
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/empleado_model.dart';
import '../repository/empleado_repository.dart';

class FormScreen extends StatefulWidget {
  final Empleado? empleado; // null = crear, non-null = editar

  const FormScreen({super.key, this.empleado});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final EmpleadoRepository _repo = EmpleadoRepository();

  late final TextEditingController _nombreCtrl;
  late final TextEditingController _edadCtrl;
  late final TextEditingController _puestoCtrl;
  late final TextEditingController _salarioCtrl;

  bool _guardando = false;
  String? _errorServidor;

  bool get _esEdicion => widget.empleado != null;

  @override
  void initState() {
    super.initState();
    final e = widget.empleado;
    _nombreCtrl = TextEditingController(text: e?.nombre ?? '');
    _edadCtrl = TextEditingController(text: e != null ? '${e.edad}' : '');
    _puestoCtrl = TextEditingController(text: e?.puesto ?? '');
    _salarioCtrl = TextEditingController(
      text: e != null ? e.salario.toString() : '',
    );
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _edadCtrl.dispose();
    _puestoCtrl.dispose();
    _salarioCtrl.dispose();
    super.dispose();
  }

  // ── Guardar ─────────────────────────────────────────────────
  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _guardando = true;
      _errorServidor = null;
    });

    final empleado = Empleado(
      id: widget.empleado?.id,
      nombre: _nombreCtrl.text.trim(),
      edad: int.tryParse(_edadCtrl.text.trim()) ?? 0,
      puesto: _puestoCtrl.text.trim(),
      salario: double.tryParse(_salarioCtrl.text.trim()) ?? 0,
    );

    // Validación del modelo (4.3 validaciones — capa modelo)
    final errorModelo = empleado.validate();
    if (errorModelo != null) {
      setState(() {
        _errorServidor = errorModelo;
        _guardando = false;
      });
      return;
    }

    // Llamada al repository con manejo de errores (4.3 Errores)
    try {
      if (_esEdicion) {
        await _repo.actualizarEmpleado(empleado);
      } else {
        await _repo.crearEmpleado(empleado);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() {
        _errorServidor = e.toString().replaceFirst('Exception: ', '');
        _guardando = false;
      });
    }
  }

  // ── UI ──────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? '✏️ Editar empleado' : '➕ Nuevo empleado'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_errorServidor != null) _buildErrorBanner(_errorServidor!),

              _buildField(
                controller: _nombreCtrl,
                label: 'Nombre completo',
                icon: Icons.person_outline,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'El nombre es obligatorio.';
                  }
                  if (v.trim().length < 2) return 'Mínimo 2 caracteres.';
                  if (v.trim().length > 100) return 'Máximo 100 caracteres.';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              _buildField(
                controller: _edadCtrl,
                label: 'Edad',
                icon: Icons.cake_outlined,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'La edad es obligatoria.';
                  }
                  final n = int.tryParse(v);
                  if (n == null) return 'Edad inválida.';
                  if (n < 18) return 'El empleado debe ser mayor de 18 años.';
                  if (n > 100) return 'Edad no válida.';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              _buildField(
                controller: _puestoCtrl,
                label: 'Puesto',
                icon: Icons.work_outline,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'El puesto es obligatorio.';
                  }
                  if (v.trim().length > 100) return 'Máximo 100 caracteres.';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              _buildField(
                controller: _salarioCtrl,
                label: 'Salario (\$)',
                icon: Icons.attach_money,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'El salario es obligatorio.';
                  }
                  final n = double.tryParse(v);
                  if (n == null) return 'Salario inválido.';
                  if (n < 0) return 'El salario no puede ser negativo.';
                  if (n > 9999999.99) return 'Salario demasiado alto.';
                  return null;
                },
              ),
              const SizedBox(height: 28),

              FilledButton.icon(
                onPressed: _guardando ? null : _guardar,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.teal,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: _guardando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(_esEdicion ? Icons.save : Icons.person_add),
                label: Text(
                  _guardando
                      ? 'Guardando…'
                      : (_esEdicion ? 'Guardar cambios' : 'Registrar empleado'),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String mensaje) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red.shade300),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.red),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              mensaje,
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.teal),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.teal, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
    );
  }
}
