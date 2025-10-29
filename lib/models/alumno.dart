class Alumno {
  final int id;
  final int grupoId; // CAMBIADO: grupo_id -> grupoId
  final String nombreCompleto; // CAMBIADO: nombre_completo -> nombreCompleto
  final String? matricula;
  final bool activo;
  final DateTime fechaInscripcion; // CAMBIADO: fecha_inscripcion -> fechaInscripcion
  
  // Campos temporales para asistencia
  String? asistenciaEstado;
  int? asistenciaId;

  Alumno({
    required this.id,
    required this.grupoId, // CAMBIADO
    required this.nombreCompleto, // CAMBIADO
    this.matricula,
    required this.activo,
    required this.fechaInscripcion, // CAMBIADO
    this.asistenciaEstado,
    this.asistenciaId,
  });

  factory Alumno.fromJson(Map<String, dynamic> json) {
    return Alumno(
      id: json['id'] ?? 0, // MANEJAR NULL
      grupoId: json['grupo_id'] ?? 0, // MANEJAR NULL - nota: snake_case del JSON
      nombreCompleto: json['nombre_completo'] ?? 'Sin nombre', // MANEJAR NULL
      matricula: json['matricula'],
      activo: json['activo'] ?? true, // MANEJAR NULL
      fechaInscripcion: json['fecha_inscripcion'] != null 
          ? DateTime.parse(json['fecha_inscripcion']) 
          : DateTime.now(), // MANEJAR NULL
      asistenciaEstado: json['asistenciaEstado'],
      asistenciaId: json['asistenciaId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'grupo_id': grupoId, // Para la API usamos snake_case
      'nombre_completo': nombreCompleto,
      'matricula': matricula,
      'activo': activo,
      'fecha_inscripcion': fechaInscripcion.toIso8601String(),
    };
  }
}