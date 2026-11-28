import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/estudiante.dart';
import 'formulario_screen.dart';

class ListaScreen extends StatefulWidget {
  const ListaScreen({super.key});

  @override
  State<ListaScreen> createState() => _ListaScreenState();
}

class _ListaScreenState extends State<ListaScreen> {
  List<Estudiante> _estudiantes = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final datos = await DBHelper.instance.obtenerTodos();
    if (!mounted) return;
    setState(() {
      _estudiantes = datos;
      _cargando = false;
    });
  }

  Future<void> _abrirFormulario([Estudiante? estudiante]) async {
    final guardado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioScreen(estudiante: estudiante),
      ),
    );
    if (guardado == true) _cargar();
  }

  Future<void> _eliminar(Estudiante e) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar estudiante'),
        content: Text('¿Seguro que deseas eliminar a ${e.nombre}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await DBHelper.instance.eliminar(e.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${e.nombre} eliminado')),
      );
      _cargar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Estudiantes (SQLite)'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _estudiantes.isEmpty
              ? const Center(
                  child: Text(
                    'No hay estudiantes registrados.\nPresiona + para agregar uno.',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: _estudiantes.length,
                  itemBuilder: (context, index) {
                    final e = _estudiantes[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(e.nombre[0].toUpperCase()),
                        ),
                        title: Text(e.nombre),
                        subtitle: Text('${e.carrera} • ${e.edad} años'),
                        onTap: () => _abrirFormulario(e),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _abrirFormulario(e),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _eliminar(e),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(),
        child: const Icon(Icons.add),
      ),
    );
  }
}