class Tarea {
  final int id;
  final String titulo;
  final String? descripcion;
  final DateTime? fechaLimite;
  final int grupoId;
  final bool aceptaEntrega;
  final String estado;
  final DateTime fechaCreacion;
  final double? calificacion;

  Tarea({
    required this.id,
    required this.titulo,
    this.descripcion,
    this.fechaLimite,
    required this.grupoId,
    required this.aceptaEntrega,
    required this.estado,
    required this.fechaCreacion,
    this.calificacion,
  });

  factory Tarea.fromJson(Map<String, dynamic> json) {
    return Tarea(
      id: json['id'],
      titulo: json['titulo'],
      descripcion: json['descripcion'],
      fechaLimite: json['fecha_limite'] != null 
          ? DateTime.parse(json['fecha_limite']) 
          : null,
      grupoId: json['grupo_id'],
      aceptaEntrega: json['acepta_entrega'],
      estado: json['estado'],
      fechaCreacion: DateTime.parse(json['fecha_creacion']),
      calificacion: json['calificacion']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'titulo': titulo,
      'descripcion': descripcion,
      'fecha_limite': fechaLimite?.toIso8601String(),
      'grupo_id': grupoId,
      'acepta_entrega': aceptaEntrega,
      'estado': estado,
      'calificacion': calificacion, // ¡ESTA LÍNEA FALTABA!
    };
  }
}