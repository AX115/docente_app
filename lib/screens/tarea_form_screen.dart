import 'package:flutter/material.dart';
import '../models/tarea.dart';
import '../services/api_service.dart';

class TareaFormScreen extends StatefulWidget {
  final Tarea? tarea;
  final int? grupoId;
  final VoidCallback? onTareaCreada;
  final VoidCallback? onTareaEditada;

  const TareaFormScreen({
    super.key,
    this.tarea,
    this.grupoId,
    this.onTareaCreada,
    this.onTareaEditada,
  });

  @override
  State<TareaFormScreen> createState() => _TareaFormScreenState();
}

class _TareaFormScreenState extends State<TareaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _calificacionController = TextEditingController();
  DateTime? _fechaLimite;
  bool _aceptaEntrega = true;

  @override
  void initState() {
    super.initState();
    if (widget.tarea != null) {
      _tituloController.text = widget.tarea!.titulo;
      _descripcionController.text = widget.tarea!.descripcion ?? '';
      _fechaLimite = widget.tarea!.fechaLimite;
      _aceptaEntrega = widget.tarea!.aceptaEntrega;
      // Si ya tiene calificación, la mostramos
      if (widget.tarea!.calificacion != null) {
        _calificacionController.text = widget.tarea!.calificacion!.toStringAsFixed(0);
      }
    }
  }

  Future<void> _seleccionarFecha() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fechaLimite ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (time != null) {
        setState(() {
          _fechaLimite = DateTime(
            picked.year,
            picked.month,
            picked.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _guardarTarea() async {
    if (_formKey.currentState!.validate()) {
      // VALIDACIÓN CRÍTICA: Verificar que tenemos un grupoId
      final grupoId = widget.tarea?.grupoId ?? widget.grupoId;
      if (grupoId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error: No se ha seleccionado un grupo para la tarea'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
        return;
      }

      try {
        // Procesar calificación
        double? calificacion;
        if (_calificacionController.text.isNotEmpty) {
          calificacion = double.tryParse(_calificacionController.text);
          if (calificacion == null || calificacion < 0 || calificacion > 100) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('La calificación debe ser un número entre 0 y 100'),
                backgroundColor: Colors.red,
              ),
            );
            return;
          }
        }

        final tarea = Tarea(
          id: widget.tarea?.id ?? 0,
          titulo: _tituloController.text,
          descripcion: _descripcionController.text.isEmpty 
              ? null 
              : _descripcionController.text,
          fechaLimite: _fechaLimite,
          grupoId: grupoId,
          aceptaEntrega: _aceptaEntrega,
          estado: widget.tarea?.estado ?? 'Pendiente',
          fechaCreacion: widget.tarea?.fechaCreacion ?? DateTime.now(),
          calificacion: calificacion, // NUEVO: Agregar calificación
        );

        if (widget.tarea == null) {
          await ApiService.crearTarea(tarea);
          widget.onTareaCreada?.call();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tarea creada correctamente')),
          );
        } else {
          await ApiService.editarTarea(tarea.id, tarea);
          widget.onTareaEditada?.call();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tarea editada correctamente')),
          );
        }

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tarea == null ? 'Crear Tarea' : 'Editar Tarea'),
        backgroundColor: Colors.blue[700],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Información del grupo (solo si estamos editando)
              if (widget.tarea != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue[700]),
                      const SizedBox(width: 10),
                      Text(
                        'Grupo ID: ${widget.tarea?.grupoId}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[700],
                        ),
                      ),
                    ],
                  ),
                ),
              
              if (widget.tarea != null) const SizedBox(height: 16),

              // Campo Título
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título de la tarea',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa un título';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Campo Descripción
              TextFormField(
                controller: _descripcionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Selector de Fecha Límite
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Fecha límite (opcional)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      readOnly: true,
                      controller: TextEditingController(
                        text: _fechaLimite != null
                            ? '${_fechaLimite!.day}/${_fechaLimite!.month}/${_fechaLimite!.year} ${_fechaLimite!.hour}:${_fechaLimite!.minute.toString().padLeft(2, '0')}'
                            : 'No establecida',
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: _seleccionarFecha,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Campo Calificación (solo cuando se edita una tarea existente)
              if (widget.tarea != null) ...[
                TextFormField(
                  controller: _calificacionController,
                  decoration: const InputDecoration(
                    labelText: 'Calificación (0-100)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.grade),
                    hintText: 'Ej: 85',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      final cal = double.tryParse(value);
                      if (cal == null || cal < 0 || cal > 100) {
                        return 'La calificación debe ser entre 0 y 100';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  'Opcional: Asigna una calificación del 0 al 100',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Switch para aceptar entregas
              SwitchListTile(
                title: const Text('Aceptar entregas'),
                subtitle: const Text('Permitir que los alumnos entreguen esta tarea'),
                value: _aceptaEntrega,
                onChanged: (value) {
                  setState(() {
                    _aceptaEntrega = value;
                  });
                },
                secondary: Icon(
                  _aceptaEntrega ? Icons.check_circle : Icons.cancel,
                  color: _aceptaEntrega ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(height: 24),

              // Botón Guardar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _guardarTarea,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    widget.tarea == null ? 'Crear Tarea' : 'Guardar Cambios',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}