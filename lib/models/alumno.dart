class Alumno {
  final int id;
  final int grupoId;
  final String nombreCompleto;
  final String? matricula;
  final bool activo;
  final DateTime fechaInscripcion;
  
  // Campos temporales para asistencia
  String? asistenciaEstado;
  int? asistenciaId;

  Alumno({
    required this.id,
    required this.grupoId,
    required this.nombreCompleto,
    this.matricula,
    required this.activo,
    required this.fechaInscripcion,
    this.asistenciaEstado,
    this.asistenciaId,
  });

  factory Alumno.fromJson(Map<String, dynamic> json) {
    return Alumno(
      id: json['id'] ?? 0,
      grupoId: json['grupo_id'] ?? 0,
      nombreCompleto: json['nombre_completo'] ?? 'Sin nombre',
      matricula: json['matricula'],
      activo: json['activo'] ?? true,
      fechaInscripcion: json['fecha_inscripcion'] != null 
          ? DateTime.parse(json['fecha_inscripcion']) 
          : DateTime.now(),
      asistenciaEstado: json['asistenciaEstado'],
      asistenciaId: json['asistenciaId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'grupo_id': grupoId,
      'nombre_completo': nombreCompleto,
      'matricula': matricula,
      'activo': activo,
      'fecha_inscripcion': fechaInscripcion.toIso8601String(),
    };
  }

  // NUEVO: Factory method para crear alumno desde QR
  factory Alumno.fromQRData(String qrData, int grupoId) {
    final parts = qrData.split('|');
    return Alumno(
      id: 0, // ID temporal, se asignará al crear en la API
      grupoId: grupoId,
      nombreCompleto: parts.length > 1 ? parts[1] : 'Alumno QR',
      matricula: parts[0],
      activo: true,
      fechaInscripcion: DateTime.now(),
    );
  }

  // NUEVO: Validar datos del QR
  static bool isValidQRData(String qrData) {
    final parts = qrData.split('|');
    return parts.isNotEmpty && parts[0].isNotEmpty;
  }
}