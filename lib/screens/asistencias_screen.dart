import 'package:flutter/material.dart';
import '../models/alumno.dart';
import '../models/asistencia.dart';
import '../services/api_service.dart';

class AsistenciasScreen extends StatefulWidget {
  final int grupoId;
  final String nombreGrupo;

  const AsistenciasScreen({
    super.key,
    required this.grupoId,
    required this.nombreGrupo,
  });

  @override
  State<AsistenciasScreen> createState() => _AsistenciasScreenState();
}

class _AsistenciasScreenState extends State<AsistenciasScreen> {
  List<Alumno> alumnos = [];
  List<Asistencia> asistencias = [];
  DateTime fechaSeleccionada = DateTime.now();
  bool isLoading = true;
  bool isSaving = false;
  String error = '';

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    try {
      setState(() {
        isLoading = true;
        error = '';
      });

      // Cargar alumnos del grupo
      final listaAlumnos = await ApiService.getAlumnosPorGrupo(widget.grupoId);
      
      // Cargar asistencias existentes para la fecha seleccionada
      final listaAsistencias = await ApiService.getAsistenciasPorGrupoYFecha(
        widget.grupoId, 
        fechaSeleccionada
      );

      setState(() {
        alumnos = listaAlumnos;
        asistencias = listaAsistencias;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> _seleccionarFecha() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: fechaSeleccionada,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    
    if (picked != null && picked != fechaSeleccionada) {
      setState(() {
        fechaSeleccionada = picked;
      });
      _cargarDatos();
    }
  }

  String _obtenerEstadoAlumno(int alumnoId) {
    final asistencia = asistencias.firstWhere(
      (a) => a.alumnoId == alumnoId,
      orElse: () => Asistencia(
        id: 0,
        grupoId: widget.grupoId,
        alumnoId: alumnoId,
        fecha: fechaSeleccionada,
        estado: 'Presente',
        fechaCreacion: DateTime.now(),
      ),
    );
    return asistencia.estado;
  }

  void _cambiarEstadoAlumno(int alumnoId, String nuevoEstado) async {
    try {
      setState(() {
        isSaving = true;
      });

      final asistencia = Asistencia(
        id: 0,
        grupoId: widget.grupoId,
        alumnoId: alumnoId,
        fecha: fechaSeleccionada,
        estado: nuevoEstado,
        fechaCreacion: DateTime.now(),
      );

      await ApiService.registrarAsistencia(asistencia);

      // Actualizar lista local
      final index = asistencias.indexWhere((a) => a.alumnoId == alumnoId);
      if (index != -1) {
        setState(() {
          asistencias[index] = asistencia.copyWith(id: asistencias[index].id);
        });
      } else {
        setState(() {
          asistencias.add(asistencia);
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Asistencia actualizada: $nuevoEstado'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al actualizar asistencia: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        isSaving = false;
      });
    }
  }

  Future<void> _guardarTodasAsistencias() async {
    try {
      setState(() {
        isSaving = true;
      });

      // Crear lista de asistencias para todos los alumnos
      final asistenciasCompletas = alumnos.map((alumno) {
        final estado = _obtenerEstadoAlumno(alumno.id);
        return Asistencia(
          id: 0,
          grupoId: widget.grupoId,
          alumnoId: alumno.id,
          fecha: fechaSeleccionada,
          estado: estado,
          fechaCreacion: DateTime.now(),
        );
      }).toList();

      await ApiService.registrarAsistenciasLote(asistenciasCompletas);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Asistencias guardadas correctamente'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar asistencias: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        isSaving = false;
      });
    }
  }

  Color _obtenerColorEstado(String estado) {
    switch (estado) {
      case 'Presente':
        return Colors.green;
      case 'Ausente':
        return Colors.red;
      case 'Justificado':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _obtenerIconoEstado(String estado) {
    switch (estado) {
      case 'Presente':
        return Icons.check_circle;
      case 'Ausente':
        return Icons.cancel;
      case 'Justificado':
        return Icons.warning;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Asistencias - ${widget.nombreGrupo}',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF667eea),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (!isLoading && alumnos.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.save_rounded),
              onPressed: isSaving ? null : _guardarTodasAsistencias,
              tooltip: 'Guardar todas las asistencias',
            ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: isLoading ? null : _cargarDatos,
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF667eea)),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Cargando asistencias...',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
          : error.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error al cargar asistencias',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        error,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey[500],
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Reintentar'),
                        onPressed: _cargarDatos,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF667eea),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : alumnos.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.people_outline_rounded,
                            size: 80,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No hay alumnos en este grupo',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Registra alumnos para poder tomar asistencia',
                            style: TextStyle(
                              color: Colors.grey[500],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        // Selector de fecha
                        Container(
                          padding: const EdgeInsets.all(16),
                          color: Colors.white,
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today_rounded, color: Colors.blue),
                              const SizedBox(width: 12),
                              const Text(
                                'Fecha:',
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  '${fechaSeleccionada.day}/${fechaSeleccionada.month}/${fechaSeleccionada.year}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_calendar_rounded),
                                onPressed: _seleccionarFecha,
                                tooltip: 'Cambiar fecha',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        
                        // Resumen
                        Container(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.blue[100]!),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildResumenItem('Total', alumnos.length, Colors.blue),
                              _buildResumenItem('Presentes', 
                                asistencias.where((a) => a.estado == 'Presente').length, 
                                Colors.green
                              ),
                              _buildResumenItem('Ausentes', 
                                asistencias.where((a) => a.estado == 'Ausente').length, 
                                Colors.red
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Lista de alumnos
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: alumnos.length,
                            itemBuilder: (context, index) {
                              final alumno = alumnos[index];
                              final estado = _obtenerEstadoAlumno(alumno.id);
                              
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: _obtenerColorEstado(estado).withOpacity(0.1),
                                    child: Icon(
                                      _obtenerIconoEstado(estado),
                                      color: _obtenerColorEstado(estado),
                                    ),
                                  ),
                                  title: Text(alumno.nombreCompleto),
                                  subtitle: alumno.matricula != null 
                                      ? Text('Matrícula: ${alumno.matricula}')
                                      : null,
                                  trailing: PopupMenuButton<String>(
                                    onSelected: (nuevoEstado) {
                                      _cambiarEstadoAlumno(alumno.id, nuevoEstado);
                                    },
                                    itemBuilder: (BuildContext context) => [
                                      PopupMenuItem(
                                        value: 'Presente',
                                        child: Row(
                                          children: const [
                                            Icon(Icons.check_circle, color: Colors.green),
                                            SizedBox(width: 8),
                                            Text('Presente'),
                                          ],
                                        ),
                                      ),
                                      PopupMenuItem(
                                        value: 'Ausente',
                                        child: Row(
                                          children: const [
                                            Icon(Icons.cancel, color: Colors.red),
                                            SizedBox(width: 8),
                                            Text('Ausente'),
                                          ],
                                        ),
                                      ),
                                      PopupMenuItem(
                                        value: 'Justificado',
                                        child: Row(
                                          children: const [
                                            Icon(Icons.warning, color: Colors.orange),
                                            SizedBox(width: 8),
                                            Text('Justificado'),
                                          ],
                                        ),
                                      ),
                                    ],
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: _obtenerColorEstado(estado).withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: _obtenerColorEstado(estado)),
                                      ),
                                      child: Text(
                                        estado,
                                        style: TextStyle(
                                          color: _obtenerColorEstado(estado),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
    );
  }

  Widget _buildResumenItem(String titulo, int cantidad, Color color) {
    return Column(
      children: [
        Text(
          cantidad.toString(),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          titulo,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}