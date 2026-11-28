class Estudiante {
  final int? id;
  final String nombre;
  final String carrera;
  final int edad;

  Estudiante({
    this.id,
    required this.nombre,
    required this.carrera,
    required this.edad,
  });

  // Convierte el objeto a Map para guardarlo en SQLite
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'nombre': nombre,
      'carrera': carrera,
      'edad': edad,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  // Crea el objeto a partir de un registro de SQLite
  factory Estudiante.fromMap(Map<String, dynamic> map) {
    return Estudiante(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      carrera: map['carrera'] as String,
      edad: map['edad'] as int,
    );
  }
}