import 'package:flutter/material.dart';
import '../models/tarea.dart';

class TareaCard extends StatelessWidget {
  final Tarea tarea;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool showGroupInfo;

  const TareaCard({
    super.key,
    required this.tarea,
    required this.onEdit,
    required this.onDelete,
    this.showGroupInfo = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool estaVencida = tarea.fechaLimite != null && 
        tarea.fechaLimite!.isBefore(DateTime.now());

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header con título y estado
            Row(
              children: [
                // Ícono de estado
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _getStatusColor(tarea.estado).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _getStatusIcon(tarea.estado),
                    color: _getStatusColor(tarea.estado),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                
                // Título y estado
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tarea.titulo,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _getStatusText(tarea.estado),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _getStatusColor(tarea.estado),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Calificación (si existe)
                if (tarea.calificacion != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getCalificacionColor(tarea.calificacion!),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.grade_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          tarea.calificacion!.toStringAsFixed(0),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                
                // Acciones
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded),
                  onSelected: (value) {
                    if (value == 'edit') onEdit();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (BuildContext context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: const [
                          Icon(Icons.edit_rounded, size: 18),
                          SizedBox(width: 8),
                          Text('Editar/Calificar'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      enabled: tarea.aceptaEntrega,
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_rounded,
                            size: 18,
                            color: tarea.aceptaEntrega 
                                ? Colors.red 
                                : Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Eliminar',
                            style: TextStyle(
                              color: tarea.aceptaEntrega 
                                  ? Colors.red 
                                  : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Descripción
            if (tarea.descripcion != null && tarea.descripcion!.isNotEmpty)
              Column(
                children: [
                  Text(
                    tarea.descripcion!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            
            // Información adicional
            Row(
              children: [
                // Fecha límite
                if (tarea.fechaLimite != null)
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 14,
                        color: estaVencida ? Colors.red : Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatearFecha(tarea.fechaLimite!),
                        style: TextStyle(
                          fontSize: 12,
                          color: estaVencida ? Colors.red : Colors.grey[600],
                          fontWeight: estaVencida ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                  ),
                
                // Entrega
                Row(
                  children: [
                    Icon(
                      tarea.aceptaEntrega 
                          ? Icons.file_upload_rounded 
                          : Icons.block_rounded,
                      size: 14,
                      color: tarea.aceptaEntrega ? Colors.green : Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      tarea.aceptaEntrega ? 'Acepta entrega' : 'No acepta entrega',
                      style: TextStyle(
                        fontSize: 12,
                        color: tarea.aceptaEntrega ? Colors.green : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Calificación con barra de progreso (si existe)
            if (tarea.calificacion != null) ...[
              const SizedBox(height: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Calificación: ',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${tarea.calificacion!.toStringAsFixed(0)}/100',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _getCalificacionColor(tarea.calificacion!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 6,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Stack(
                      children: [
                        LayoutBuilder(
                          builder: (context, constraints) {
                            return Container(
                              width: constraints.maxWidth * (tarea.calificacion! / 100),
                              decoration: BoxDecoration(
                                color: _getCalificacionColor(tarea.calificacion!),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            
            // Fecha de creación
            const SizedBox(height: 8),
            Text(
              'Creada: ${_formatearFechaSimple(tarea.fechaCreacion)}',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return Colors.orange;
      case 'entregada':
        return Colors.green;
      case 'calificada':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return Icons.pending_actions_rounded;
      case 'entregada':
        return Icons.assignment_turned_in_rounded;
      case 'calificada':
        return Icons.grade_rounded;
      default:
        return Icons.assignment_rounded;
    }
  }

  String _getStatusText(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return 'Pendiente de entrega';
      case 'entregada':
        return 'Entregada';
      case 'calificada':
        return 'Calificada';
      default:
        return estado;
    }
  }

  Color _getCalificacionColor(double calificacion) {
    if (calificacion >= 90) return Colors.green;
    if (calificacion >= 80) return Colors.lightGreen;
    if (calificacion >= 70) return Colors.orange;
    if (calificacion >= 60) return Colors.amber;
    return Colors.red;
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day}/${fecha.month}/${fecha.year} ${fecha.hour}:${fecha.minute.toString().padLeft(2, '0')}';
  }

  String _formatearFechaSimple(DateTime fecha) {
    return '${fecha.day}/${fecha.month}/${fecha.year}';
  }
}