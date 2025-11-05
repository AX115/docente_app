import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/grupo.dart';
import '../models/alumno.dart';
import '../models/asistencia.dart';
import '../widgets/qrScanner_widget.dart'; // CORREGIDO: Importar el widget correcto

class AsistenciaScreen extends StatefulWidget {
  final int? grupoId;
  final String? nombreGrupo;

  const AsistenciaScreen({
    super.key,
    this.grupoId,
    this.nombreGrupo,
  });

  @override
  State<AsistenciaScreen> createState() => _AsistenciaScreenState();
}

class _AsistenciaScreenState extends State<AsistenciaScreen> {
  List<Grupo> _grupos = [];
  Grupo? _grupoSeleccionado;
  List<Alumno> _alumnos = [];
  DateTime _fechaSeleccionada = DateTime.now();
  bool _cargando = false;
  bool _asistenciasCargadas = false;

  @override
  void initState() {
    super.initState();
    _cargarGrupos();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.grupoId != null && _grupos.isNotEmpty) {
      _seleccionarGrupoPorId(widget.grupoId!);
    }
  }

  void _seleccionarGrupoPorId(int grupoId) {
    final grupo = _grupos.firstWhere(
      (g) => g.id == grupoId,
      orElse: () => _grupos.first,
    );
    setState(() {
      _grupoSeleccionado = grupo;
    });
    _cargarAlumnos();
  }

  Future<void> _cargarGrupos() async {
    setState(() {
      _cargando = true;
    });
    try {
      final grupos = await ApiService.getGrupos();
      setState(() {
        _grupos = grupos;
        _cargando = false;
      });

      if (widget.grupoId != null && grupos.isNotEmpty) {
        _seleccionarGrupoPorId(widget.grupoId!);
      }
    } catch (e) {
      setState(() {
        _cargando = false;
      });
      _mostrarError('Error al cargar grupos: $e');
    }
  }

  Future<void> _cargarAlumnos() async {
    if (_grupoSeleccionado == null) return;

    setState(() {
      _cargando = true;
      _asistenciasCargadas = false;
    });

    try {
      final alumnos = await ApiService.getAlumnosPorGrupo(_grupoSeleccionado!.id);
      final asistenciasExistentes = await ApiService.getAsistenciasPorGrupoYFecha(
        _grupoSeleccionado!.id,
        _fechaSeleccionada,
      );

      final asistenciasMap = {
        for (var asistencia in asistenciasExistentes) asistencia.alumno_id: asistencia
      };

      // Asignar estados de asistencia a cada alumno
      for (var alumno in alumnos) {
        if (asistenciasMap.containsKey(alumno.id)) {
          final asistencia = asistenciasMap[alumno.id]!;
          alumno.asistenciaEstado = asistencia.estado;
          alumno.asistenciaId = asistencia.id;
        } else {
          alumno.asistenciaEstado = 'presente';
          alumno.asistenciaId = null;
        }
      }

      setState(() {
        _alumnos = alumnos;
        _cargando = false;
        _asistenciasCargadas = true;
      });
    } catch (e) {
      setState(() {
        _cargando = false;
      });
      _mostrarError('Error al cargar alumnos: $e');
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> _seleccionarFecha() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _fechaSeleccionada) {
      setState(() {
        _fechaSeleccionada = picked;
        _asistenciasCargadas = false;
      });
      if (_grupoSeleccionado != null) {
        _cargarAlumnos();
      }
    }
  }

  void _cambiarEstadoAsistencia(int index, String estado) {
    setState(() {
      _alumnos[index].asistenciaEstado = estado.toLowerCase();
    });
  }

  void _onAsistenciaQRRegistrada(String studentId) {
    // Buscar el alumno en la lista
    final index = _alumnos.indexWhere(
      (a) => a.id.toString() == studentId.replaceAll('AL', ''),
    );
    
    if (index != -1) {
      setState(() {
        _alumnos[index].asistenciaEstado = 'presente';
      });
      
      // Mostrar confirmación
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Asistencia QR registrada para ${_alumnos[index].nombreCompleto}'),
          backgroundColor: Colors.green,
        ),
      );
      
      // Guardar automáticamente después del QR
      _guardarAsistencias();
    }
  }

  Future<void> _guardarAsistencias() async {
    if (_grupoSeleccionado == null) return;

    setState(() {
      _cargando = true;
    });

    try {
      final asistencias = _alumnos.map((alumno) {
        return Asistencia(
          id: alumno.asistenciaId ?? 0,
          grupo_id: _grupoSeleccionado!.id,
          alumno_id: alumno.id,
          fecha: _fechaSeleccionada,
          estado: alumno.asistenciaEstado ?? 'presente',
          observaciones: null,
          fecha_registro: DateTime.now(),
        );
      }).toList();

      await ApiService.registrarAsistenciasLote(asistencias);

      setState(() {
        _cargando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Asistencias guardadas correctamente'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _cargando = false;
      });
      _mostrarError('Error al guardar asistencias: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.nombreGrupo != null 
            ? 'Asistencia - ${widget.nombreGrupo}'
            : 'Tomar Asistencia',
        ),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.grupoId == null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Seleccionar Grupo',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButton<Grupo>(
                        value: _grupoSeleccionado,
                        isExpanded: true,
                        hint: const Text('Selecciona un grupo'),
                        items: _grupos.map((Grupo grupo) {
                          return DropdownMenuItem<Grupo>(
                            value: grupo,
                            child: Text(
                              '${grupo.nombreGrupo} - ${grupo.grado} ${grupo.turno}',
                            ),
                          );
                        }).toList(),
                        onChanged: (Grupo? nuevoGrupo) {
                          setState(() {
                            _grupoSeleccionado = nuevoGrupo;
                            _asistenciasCargadas = false;
                          });
                          if (nuevoGrupo != null) {
                            _cargarAlumnos();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Text(
                      'Fecha:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      DateFormat('dd/MM/yyyy').format(_fechaSeleccionada),
                      style: const TextStyle(fontSize: 16),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: _seleccionarFecha,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            if (widget.grupoId != null && _grupoSeleccionado != null)
              Card(
                color: Colors.orange[50],
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      Icon(Icons.group, color: Colors.orange[700]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Grupo: ${_grupoSeleccionado!.nombreGrupo} - ${_grupoSeleccionado!.grado} ${_grupoSeleccionado!.turno}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.orange[800],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            if (widget.grupoId != null && _grupoSeleccionado != null)
              const SizedBox(height: 16),

            // CORREGIDO: Widget QR Scanner para asistencias
            if (_grupoSeleccionado != null && _alumnos.isNotEmpty)
              QRScannerWidget( // AHORA SÍ EXISTE ESTE WIDGET
                grupoId: _grupoSeleccionado!.id,
                alumnos: _alumnos,
                onAsistenciaRegistrada: _onAsistenciaQRRegistrada,
              ),

            if (_grupoSeleccionado != null && _alumnos.isNotEmpty)
              const SizedBox(height: 16),

            if (_grupoSeleccionado != null && _asistenciasCargadas)
              Expanded(
                child: Card(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            const Text(
                              'Lista de Alumnos',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'Total: ${_alumnos.length}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: _cargando
                            ? const Center(child: CircularProgressIndicator())
                            : _alumnos.isEmpty
                                ? const Center(
                                    child: Text('No hay alumnos en este grupo'),
                                  )
                                : ListView.builder(
                                    itemCount: _alumnos.length,
                                    itemBuilder: (context, index) {
                                      final alumno = _alumnos[index];
                                      return _buildAlumnoItem(alumno, index);
                                    },
                                  ),
                      ),
                    ],
                  ),
                ),
              ),

            if (_grupoSeleccionado != null && _asistenciasCargadas && _alumnos.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _cargando ? null : _guardarAsistencias,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                    child: _cargando
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Guardar Asistencias',
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlumnoItem(Alumno alumno, int index) {
    final estadoActual = alumno.asistenciaEstado ?? 'presente';
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    alumno.nombreCompleto,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (alumno.matricula != null)
                    Text(
                      'Matrícula: ${alumno.matricula}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                ],
              ),
            ),

            Row(
              children: [
                _buildBotonAsistencia(
                  'presente',
                  'P',
                  Colors.green,
                  estadoActual == 'presente',
                  index,
                ),
                const SizedBox(width: 8),
                
                _buildBotonAsistencia(
                  'ausente',
                  'A',
                  Colors.red,
                  estadoActual == 'ausente',
                  index,
                ),
                const SizedBox(width: 8),
                
                _buildBotonAsistencia(
                  'justificado',
                  'J',
                  Colors.orange,
                  estadoActual == 'justificado',
                  index,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBotonAsistencia(String estado, String texto, Color color, bool seleccionado, int index) {
    return Tooltip(
      message: estado.toUpperCase(),
      child: GestureDetector(
        onTap: () => _cambiarEstadoAsistencia(index, estado),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: seleccionado ? color : Colors.transparent,
            border: Border.all(color: color),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Text(
              texto,
              style: TextStyle(
                color: seleccionado ? Colors.white : color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }
}