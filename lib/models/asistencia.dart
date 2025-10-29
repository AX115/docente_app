class Asistencia {
  final int id;
  final int grupo_id;
  final int alumno_id;
  final DateTime fecha;
  final String estado; // presente, ausente, justificado, tardanza
  final String? observaciones;
  final DateTime fecha_registro; // Cambiado de fechaCreacion

  Asistencia({
    required this.id,
    required this.grupo_id,
    required this.alumno_id,
    required this.fecha,
    required this.estado,
    this.observaciones,
    required this.fecha_registro,
  });

  factory Asistencia.fromJson(Map<String, dynamic> json) {
    return Asistencia(
      id: json['id'],
      grupo_id: json['grupo_id'],
      alumno_id: json['alumno_id'],
      fecha: DateTime.parse(json['fecha']),
      estado: json['estado'],
      observaciones: json['observaciones'],
      fecha_registro: DateTime.parse(json['fecha_registro']), // Asegúrate que coincida con tu API
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'grupo_id': grupo_id,
      'alumno_id': alumno_id,
      'fecha': fecha.toIso8601String(),
      'estado': estado,
      'observaciones': observaciones,
    };
  }
}