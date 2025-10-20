class Grupo {
  final int id;
  final String nombreGrupo;
  final int? alumnosInscritos;
  final String grado;
  final String turno;
  final String? docenteTitular;
  final String salon;
  final bool activo;
  final DateTime fechaCreacion;

  Grupo({
    required this.id,
    required this.nombreGrupo,
    this.alumnosInscritos,
    required this.grado,
    required this.turno,
    this.docenteTitular,
    required this.salon,
    required this.activo,
    required this.fechaCreacion,
  });

  factory Grupo.fromJson(Map<String, dynamic> json) {
    return Grupo(
      id: json['id'],
      nombreGrupo: json['nombre_grupo'],
      alumnosInscritos: json['alumnos_inscritos'],
      grado: json['grado'],
      turno: json['turno'],
      docenteTitular: json['docente_titular'],
      salon: json['salon'],
      activo: json['activo'],
      fechaCreacion: DateTime.parse(json['fecha_creacion']),
    );
  }
}