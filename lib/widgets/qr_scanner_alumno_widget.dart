import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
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
  MobileScannerController cameraController = MobileScannerController();
  bool _isScanning = false;
  String _ultimoResultado = '';
  final List<Alumno> _alumnosRegistrados = [];
  bool _cameraActive = false;

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }

  void _onQRCodeDetected(BarcodeCapture capture) {
    final List<Barcode> barcodes = capture.barcodes;
    
    if (barcodes.isNotEmpty && !_isScanning) {
      final String qrResult = barcodes.first.rawValue ?? '';
      
      if (qrResult.isNotEmpty) {
        _procesarQRResultado(qrResult);
      }
    }
  }

  Future<void> _procesarQRResultado(String qrResult) async {
    if (_isScanning) return;

    setState(() {
      _isScanning = true;
    });

    try {
      final qrInfo = QRService.parseQRAlumnoResult(qrResult);
      final matricula = qrInfo['matricula']!;
      final nombre = qrInfo['nombre']!;

      // Pausar temporalmente el escáner para evitar múltiples escaneos
      cameraController.stop();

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

      // Reanudar el escáner después de un breve delay
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        cameraController.start();
      }

    } catch (e) {
      _mostrarResultado('❌ Error: $e', false);
      // Reanudar el escáner en caso de error
      if (mounted) {
        cameraController.start();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
      }
    }
  }

  void _toggleCamera() {
    setState(() {
      _cameraActive = !_cameraActive;
    });
    
    if (_cameraActive) {
      cameraController.start();
    } else {
      cameraController.stop();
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
            
            // Botón para activar/desactivar cámara
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _toggleCamera,
                icon: _cameraActive 
                    ? Icon(Icons.camera_alt) // Sin const
                    : Icon(Icons.camera_alt), // Sin const
                label: Text(
                  _cameraActive ? 'Apagar Cámara' : 'Activar Cámara QR',
                  style: TextStyle(fontSize: 16), // Sin const
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _cameraActive ? Colors.red : Colors.purple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            
            // Vista de la cámara cuando está activa
            if (_cameraActive) ...[
              const SizedBox(height: 16),
              Container(
                height: 300,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.purple, width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  children: [
                    MobileScanner(
                      controller: cameraController,
                      onDetect: _onQRCodeDetected,
                    ),
                    
                    // Overlay para ayudar al escaneo
                    Center(
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white, width: 2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    
                    // Indicador de escaneo
                    if (_isScanning)
                      Container(
                        color: Colors.black54,
                        child: const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(color: Colors.white),
                              SizedBox(height: 16),
                              Text(
                                'Procesando QR...',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              
              const SizedBox(height: 12),
              const Text(
                'Enfoca el código QR dentro del marco para escanear automáticamente',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            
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