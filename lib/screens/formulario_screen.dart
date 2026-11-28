import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/estudiante.dart';

class FormularioScreen extends StatefulWidget {
  final Estudiante? estudiante; // null = crear, con datos = editar

  const FormularioScreen({super.key, this.estudiante});

  @override
  State<FormularioScreen> createState() => _FormularioScreenState();
}

class _FormularioScreenState extends State<FormularioScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _carreraCtrl;
  late final TextEditingController _edadCtrl;

  bool get _esEdicion => widget.estudiante != null;

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.estudiante?.nombre ?? '');
    _carreraCtrl = TextEditingController(text: widget.estudiante?.carrera ?? '');
    _edadCtrl = TextEditingController(text: widget.estudiante?.edad.toString() ?? '');
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _carreraCtrl.dispose();
    _edadCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final estudiante = Estudiante(
      id: widget.estudiante?.id,
      nombre: _nombreCtrl.text.trim(),
      carrera: _carreraCtrl.text.trim(),
      edad: int.parse(_edadCtrl.text.trim()),
    );

    if (_esEdicion) {
      await DBHelper.instance.actualizar(estudiante);
    } else {
      await DBHelper.instance.insertar(estudiante);
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar estudiante' : 'Nuevo estudiante'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nombreCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Ingresa el nombre' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _carreraCtrl,
                decoration: const InputDecoration(
                  labelText: 'Carrera',
                  prefixIcon: Icon(Icons.school),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Ingresa la carrera' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _edadCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Edad',
                  prefixIcon: Icon(Icons.cake),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final edad = int.tryParse(v?.trim() ?? '');
                  if (edad == null) return 'Ingresa una edad válida';
                  if (edad < 1 || edad > 120) return 'Edad fuera de rango';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _guardar,
                icon: const Icon(Icons.save),
                label: Text(_esEdicion ? 'Actualizar' : 'Guardar'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}