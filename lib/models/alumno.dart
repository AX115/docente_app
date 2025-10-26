class Alumno {
  final int id;
  final String nombre;
  final String? apellidos;
  final String? matricula;
  final int grupoId;
  final bool activo;
  final DateTime fechaCreacion;

  Alumno({
    required this.id,
    required this.nombre,
    this.apellidos,
    this.matricula,
    required this.grupoId,
    required this.activo,
    required this.fechaCreacion,
  });

  factory Alumno.fromJson(Map<String, dynamic> json) {
    return Alumno(
      id: json['id'],
      nombre: json['nombre'],
      apellidos: json['apellidos'],
      matricula: json['matricula'],
      grupoId: json['grupo_id'],
      activo: json['activo'],
      fechaCreacion: DateTime.parse(json['fecha_creacion']),
    );
  }

  String get nombreCompleto {
    return apellidos != null ? '$nombre $apellidos' : nombre;
  }
}