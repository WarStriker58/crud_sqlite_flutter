import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/estudiante.dart';

class DBHelper {
  // Singleton: una sola instancia de la base de datos
  static final DBHelper instance = DBHelper._();
  DBHelper._();

  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'estudiantes.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE estudiantes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL,
            carrera TEXT NOT NULL,
            edad INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  // CREATE
  Future<int> insertar(Estudiante estudiante) async {
    final db = await database;
    return db.insert('estudiantes', estudiante.toMap());
  }

  // READ
  Future<List<Estudiante>> obtenerTodos() async {
    final db = await database;
    final maps = await db.query('estudiantes', orderBy: 'id DESC');
    return maps.map((m) => Estudiante.fromMap(m)).toList();
  }

  // UPDATE
  Future<int> actualizar(Estudiante estudiante) async {
    final db = await database;
    return db.update(
      'estudiantes',
      estudiante.toMap(),
      where: 'id = ?',
      whereArgs: [estudiante.id],
    );
  }

  // DELETE
  Future<int> eliminar(int id) async {
    final db = await database;
    return db.delete('estudiantes', where: 'id = ?', whereArgs: [id]);
  }
}