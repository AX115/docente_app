import 'package:flutter/material.dart';
import '../services/qr_service.dart';
import '../models/alumno.dart';

class QRScannerAlumnoWidget extends StatefulWidget {
  final int grupoId;
  final Function(Alumno) onAlumnoRegistrado;
  final String nombreGrupo;

  const QRScannerAlumnoWidget({
    super.key,
    required this.grupoId,
    required this.onAlumnoRegistrado,
    required this.nombreGrupo,
  });

  @override
  _QRScannerAlumnoWidgetState createState() => _QRScannerAlumnoWidgetState();
}

class _QRScannerAlumnoWidgetState extends State<QRScannerAlumnoWidget> {
  bool _isScanning = false;
  String _ultimoResultado = '';
  final List<Alumno> _alumnosRegistrados = [];

  Future<void> _scanQRForAlumno() async {
    if (_isScanning) return;

    setState(() {
      _isScanning = true;
      _ultimoResultado = '';
    });

    try {
      final qrResult = await QRService.scanQRForAlumno();
      
      if (qrResult != null && qrResult.isNotEmpty) {
        final qrInfo = QRService.parseQRAlumnoResult(qrResult);
        final matricula = qrInfo['matricula']!;
        final nombre = qrInfo['nombre']!;

        // Mostrar diálogo de confirmación
        final confirmar = await _mostrarDialogoConfirmacion(nombre, matricula);
        
        if (confirmar == true) {
          // Registrar alumno
          final alumnoRegistrado = await QRService.registrarAlumnoDesdeQR(
            qrData: qrResult,
            grupoId: widget.grupoId,
          );

          _alumnosRegistrados.add(alumnoRegistrado);
          widget.onAlumnoRegistrado(alumnoRegistrado);

          _mostrarResultado(
            '✅ Alumno registrado\n$nombre\nMatrícula: $matricula', 
            true
          );
          
          setState(() {
            _ultimoResultado = '$nombre ($matricula)';
          });
        } else {
          _mostrarResultado('❌ Registro cancelado', false);
        }
      } else {
        _mostrarResultado('❌ QR no válido o vacío', false);
      }
    } catch (e) {
      _mostrarResultado('❌ Error: $e', false);
    } finally {
      setState(() {
        _isScanning = false;
      });
    }
  }

  Future<bool?> _mostrarDialogoConfirmacion(String nombre, String matricula) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Registro'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('¿Agregar este alumno al grupo?'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nombre: $nombre',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text('Matrícula: $matricula'),
                  Text('Grupo: ${widget.nombreGrupo}'),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }

  void _mostrarResultado(String mensaje, bool esExitoso) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          mensaje,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: esExitoso ? Colors.green : Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _mostrarListaAlumnos() {
    if (_alumnosRegistrados.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Alumnos Registrados'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _alumnosRegistrados.length,
            itemBuilder: (context, index) {
              final alumno = _alumnosRegistrados[index];
              return ListTile(
                leading: const Icon(Icons.person, color: Colors.blue),
                title: Text(alumno.nombreCompleto),
                subtitle: Text('Matrícula: ${alumno.matricula ?? "N/A"}'),
                trailing: Icon(Icons.check_circle, color: Colors.green[700]),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.person_add_alt_1, color: Colors.purple),
                SizedBox(width: 8),
                Text(
                  'Agregar Alumno con QR',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Escanea el código QR de un alumno para agregarlo automáticamente al grupo',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isScanning ? null : _scanQRForAlumno,
                icon: _isScanning 
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.qr_code_scanner),
                label: Text(
                  _isScanning ? 'Escaneando...' : 'Escanear Código QR',
                  style: const TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            
            if (_ultimoResultado.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Último registro: $_ultimoResultado',
                        style: TextStyle(
                          color: Colors.green[800],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            if (_alumnosRegistrados.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _mostrarListaAlumnos,
                  icon: const Icon(Icons.list),
                  label: Text(
                    'Ver ${_alumnosRegistrados.length} alumno(s) registrado(s)',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.blue,
                    side: const BorderSide(color: Colors.blue),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}