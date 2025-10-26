import 'package:flutter/material.dart';
import '../models/asistencia.dart';

class AsistenciaCard extends StatelessWidget {
  final Asistencia asistencia;
  final String nombreGrupo; // AGREGADO: Necesitamos el nombre del grupo
  final int totalAlumnos;   // AGREGADO: Para mostrar estadísticas
  final int alumnosPresentes; // AGREGADO: Para mostrar estadísticas
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const AsistenciaCard({
    super.key,
    required this.asistencia,
    required this.nombreGrupo, // AGREGADO
    required this.totalAlumnos, // AGREGADO
    required this.alumnosPresentes, // AGREGADO
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    // Calcular estadísticas basadas en los datos proporcionados
    final alumnosAusentes = totalAlumnos - alumnosPresentes;
    final porcentajeAsistencia = totalAlumnos > 0 
        ? (alumnosPresentes / totalAlumnos * 100).round() 
        : 0;
    final registroCompleto = totalAlumnos > 0;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              // Ícono de asistencia
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFf46b45), Color(0xFFeea849)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.assignment_ind_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              
              // Información de la asistencia
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nombreGrupo, // USAR el nombreGrupo proporcionado
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Fecha: ${_formatearFecha(asistencia.fecha)}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Hora: ${_formatearHora(asistencia.fecha)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        // Estadísticas de asistencia
                        Icon(
                          Icons.check_circle_rounded,
                          size: 14,
                          color: Colors.green[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$alumnosPresentes presentes',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.green[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 12),
                        
                        Icon(
                          Icons.cancel_rounded,
                          size: 14,
                          color: Colors.red[500],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$alumnosAusentes ausentes',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.red[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        
                        const Spacer(),
                        
                        // Porcentaje de asistencia
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _getColorPorcentaje(porcentajeAsistencia),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$porcentajeAsistencia%',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Flecha indicadora
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day}/${fecha.month}/${fecha.year}';
  }

  String _formatearHora(DateTime fecha) {
    return '${fecha.hour}:${fecha.minute.toString().padLeft(2, '0')}';
  }

  Color _getColorPorcentaje(int porcentaje) {
    if (porcentaje >= 90) return Colors.green;
    if (porcentaje >= 70) return Colors.orange;
    return Colors.red;
  }
}