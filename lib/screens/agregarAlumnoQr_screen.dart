import 'package:flutter/material.dart';
import '../widgets/qr_scanner_alumno_widget.dart';
import '../models/alumno.dart';
import '../services/api_service.dart';

class AgregarAlumnoQRScreen extends StatefulWidget {
  final int grupoId;
  final String nombreGrupo;

  const AgregarAlumnoQRScreen({
    super.key,
    required this.grupoId,
    required this.nombreGrupo,
  });

  @override
  State<AgregarAlumnoQRScreen> createState() => _AgregarAlumnoQRScreenState();
}

class _AgregarAlumnoQRScreenState extends State<AgregarAlumnoQRScreen> {
  List<Alumno> _alumnosExistentes = [];
  bool _cargandoAlumnos = true;

  @override
  void initState() {
    super.initState();
    _cargarAlumnosExistentes();
  }

  Future<void> _cargarAlumnosExistentes() async {
    try {
      final alumnos = await ApiService.getAlumnosPorGrupo(widget.grupoId);
      setState(() {
        _alumnosExistentes = alumnos;
        _cargandoAlumnos = false;
      });
    } catch (e) {
      setState(() {
        _cargandoAlumnos = false;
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

  void _onAlumnoRegistrado(Alumno alumno) {
    setState(() {
      _alumnosExistentes.add(alumno);
    });
    _cargarAlumnosExistentes(); // Recargar lista completa
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Agregar Alumnos - ${widget.nombreGrupo}'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Widget de escáner QR
            QRScannerAlumnoWidget(
              grupoId: widget.grupoId,
              onAlumnoRegistrado: _onAlumnoRegistrado,
              nombreGrupo: widget.nombreGrupo,
            ),
            
            const SizedBox(height: 20),
            
            // Lista de alumnos existentes
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.people, color: Colors.blue),
                        SizedBox(width: 8),
                        Text(
                          'Alumnos en el Grupo',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Total: ${_alumnosExistentes.length} alumnos',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    _cargandoAlumnos
                        ? const Center(child: CircularProgressIndicator())
                        : _alumnosExistentes.isEmpty
                            ? const Center(
                                child: Column(
                                  children: [
                                    Icon(Icons.people_outline, size: 50, color: Colors.grey),
                                    SizedBox(height: 8),
                                    Text(
                                      'No hay alumnos en este grupo',
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ],
                                ),
                              )
                            : SizedBox(
                                height: 200,
                                child: ListView.builder(
                                  itemCount: _alumnosExistentes.length,
                                  itemBuilder: (context, index) {
                                    final alumno = _alumnosExistentes[index];
                                    return ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor: Colors.blue[100],
                                        child: const Icon(Icons.person, color: Colors.blue),
                                      ),
                                      title: Text(alumno.nombreCompleto),
                                      subtitle: Text(
                                        alumno.matricula ?? 'Sin matrícula',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      trailing: const Icon(Icons.check_circle, color: Colors.green),
                                    );
                                  },
                                ),
                              ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Información adicional
            Card(
              color: Colors.blue[50],
              child: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Instrucciones:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '1. Los códigos QR deben contener matrícula y nombre separados por "|"\n'
                      '2. Ejemplo: MAT2024001|Juan Pérez García\n'
                      '3. El sistema verificará que la matrícula no esté duplicada\n'
                      '4. Confirma los datos antes de agregar al alumno',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}