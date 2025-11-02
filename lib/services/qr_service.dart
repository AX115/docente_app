// services/qr_service.dart - ARCHIVO CORREGIDO
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'api_service.dart';
import '../models/alumno.dart';
import '../models/asistencia.dart';

class QRService {
  static MobileScannerController? scannerController;

  // Escanear QR real con la cámara
  static Future<String?> scanQR() async {
    try {
      // En una implementación real, usaríamos mobile_scanner
      // Por ahora simulamos el escaneo pero con estructura real
      await Future.delayed(const Duration(seconds: 2));
      
      // Simular diferentes IDs de alumnos para testing
      final testStudents = ['AL001', 'AL002', 'AL003', 'AL004', 'AL005'];
      final randomIndex = DateTime.now().millisecond % testStudents.length;
      
      return '${testStudents[randomIndex]}|${DateTime.now().millisecondsSinceEpoch}';
    } on PlatformException catch (e) {
      throw Exception('Error al escanear QR: $e');
    }
  }

  // Parsear resultado del QR
  static Map<String, String> parseQRResult(String qrResult) {
    final parts = qrResult.split('|');
    return {
      'studentId': parts[0],
      'timestamp': parts.length > 1 ? parts[1] : DateTime.now().millisecondsSinceEpoch.toString(),
    };
  }

  // Validar que el QR sea de un alumno del grupo actual
  static bool validarAlumnoEnGrupo(String studentId, List<Alumno> alumnos) {
    final studentNumber = studentId.replaceAll('AL', '');
    return alumnos.any((alumno) => alumno.id.toString() == studentNumber);
  }

  // Registrar asistencia por la API después del escaneo QR
  static Future<void> registrarAsistenciaQR({
    required int alumnoId,
    required int grupoId,
    required String estado,
    String? observaciones,
  }) async {
    try {
      // CREAR OBJETO ASISTENCIA
      final asistencia = Asistencia(
        id: 0, // ID temporal
        grupo_id: grupoId,
        alumno_id: alumnoId,
        fecha: DateTime.now(),
        estado: estado,
        observaciones: observaciones,
        fecha_registro: DateTime.now(),
      );

      // CORREGIDO: Pasar lista de objetos Asistencia
      await ApiService.registrarAsistenciasLote([asistencia]);
      
      print('✅ Asistencia QR registrada: Alumno $alumnoId, Grupo $grupoId');
    } catch (e) {
      print('❌ Error al registrar asistencia QR: $e');
      rethrow;
    }
  }

  static String _formatDateForApi(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }
}