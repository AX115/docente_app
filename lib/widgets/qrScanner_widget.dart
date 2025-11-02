// widgets/qr_scanner_widget.dart
import 'package:flutter/material.dart';
import '../services/qr_service.dart';

class QRScannerWidget extends StatefulWidget {
  final int grupoId;
  final List<dynamic> alumnos;
  final Function(String) onAsistenciaRegistrada;

  const QRScannerWidget({
    super.key,
    required this.grupoId,
    required this.alumnos,
    required this.onAsistenciaRegistrada,
  });

  @override
  _QRScannerWidgetState createState() => _QRScannerWidgetState();
}

class _QRScannerWidgetState extends State<QRScannerWidget> {
  bool _isScanning = false;
  String _ultimoResultado = '';

  Future<void> _scanQR() async {
    if (_isScanning) return;

    setState(() {
      _isScanning = true;
      _ultimoResultado = '';
    });

    try {
      final qrResult = await QRService.scanQR();
      
      if (qrResult != null && qrResult.isNotEmpty) {
        final studentData = QRService.parseQRResult(qrResult);
        final studentId = studentData['studentId']!;
        
        // Validar que el alumno pertenece al grupo
        final alumnoValido = QRService.validarAlumnoEnGrupo(studentId, widget.alumnos);
        
        if (alumnoValido) {
          // Registrar asistencia automáticamente como "presente"
          await _registrarAsistenciaQR(studentId);
          _mostrarResultado('✅ Asistencia registrada\nAlumno: $studentId', true);
          widget.onAsistenciaRegistrada(studentId);
        } else {
          _mostrarResultado('❌ Alumno no pertenece a este grupo\nID: $studentId', false);
        }
        
        setState(() {
          _ultimoResultado = studentId;
        });
      } else {
        _mostrarResultado('❌ QR no válido o vacío', false);
      }
    } catch (e) {
      _mostrarResultado('❌ Error al escanear: $e', false);
    } finally {
      setState(() {
        _isScanning = false;
      });
    }
  }

  Future<void> _registrarAsistenciaQR(String studentId) async {
    try {
      // Buscar el alumno en la lista
      final alumno = widget.alumnos.firstWhere(
        (a) => a.id.toString() == studentId.replaceAll('AL', ''),
      );

      // Actualizar estado localmente
      alumno.asistenciaEstado = 'presente';
      
      // Aquí podrías hacer una llamada a la API si es necesario
      print('Asistencia QR registrada: $studentId - Grupo: ${widget.grupoId}');
      
    } catch (e) {
      print('Error al registrar asistencia QR: $e');
      throw Exception('No se pudo registrar la asistencia');
    }
  }

  void _mostrarResultado(String mensaje, bool esExitoso) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          mensaje,
          style: TextStyle(
            color: esExitoso ? Colors.white : Colors.white,
          ),
        ),
        backgroundColor: esExitoso ? Colors.green : Colors.red,
        duration: const Duration(seconds: 3),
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
                Icon(Icons.qr_code_scanner, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  'Registro Rápido con QR',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Escanea el código QR de un alumno para registrar asistencia automáticamente',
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
                onPressed: _isScanning ? null : _scanQR,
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
                  backgroundColor: Colors.blue,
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
          ],
        ),
      ),
    );
  }
}