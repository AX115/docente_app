class Asistencia {
  final int id;
  final int grupoId;
  final int alumnoId;
  final DateTime fecha;
  final String estado;
  final String? observaciones;
  final DateTime fechaCreacion;

  String get nombreGrupo => 'Grupo $grupoId'; // O obtener del grupo real
  String get horaRegistro => '${fecha.hour}:${fecha.minute.toString().padLeft(2, '0')}';
  bool get registroCompleto => estado != 'Pendiente';

  int get asistencias => estado == 'Presente' ? 1 : 0;
  int get faltas => estado == 'Ausente' ? 1 : 0;

  Asistencia({
    required this.id,
    required this.grupoId,
    required this.alumnoId,
    required this.fecha,
    required this.estado,
    this.observaciones,
    required this.fechaCreacion,
  });

  factory Asistencia.fromJson(Map<String, dynamic> json) {
    return Asistencia(
      id: json['id'],
      grupoId: json['grupo_id'],
      alumnoId: json['alumno_id'],
      fecha: DateTime.parse(json['fecha']),
      estado: json['estado'],
      observaciones: json['observaciones'],
      fechaCreacion: DateTime.parse(json['fecha_creacion']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'grupo_id': grupoId,
      'alumno_id': alumnoId,
      'fecha': fecha.toIso8601String(),
      'estado': estado,
      'observaciones': observaciones,
    };
  }

  Asistencia copyWith({
    int? id,
    int? grupoId,
    int? alumnoId,
    DateTime? fecha,
    String? estado,
    String? observaciones,
    DateTime? fechaCreacion,
  }) {
    return Asistencia(
      id: id ?? this.id,
      grupoId: grupoId ?? this.grupoId,
      alumnoId: alumnoId ?? this.alumnoId,
      fecha: fecha ?? this.fecha,
      estado: estado ?? this.estado,
      observaciones: observaciones ?? this.observaciones,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }
}