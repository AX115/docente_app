// services/qr_service.dart
import 'package:flutter/services.dart';

class QRService {
  // Simula el escaneo de QR (en una app real usarías mobile_scanner)
  static Future<String?> scanQR() async {
    try {
      // En una implementación real, aquí integrarías con mobile_scanner
      // Por ahora simulamos diferentes resultados para testing
      await Future.delayed(const Duration(seconds: 2));
      
      // Simular diferentes IDs de alumnos para testing
      final testStudents = ['AL001', 'AL002', 'AL003', 'AL004', 'AL005'];
      final randomIndex = DateTime.now().millisecond % testStudents.length;
      
      return '${testStudents[randomIndex]}|${DateTime.now().millisecondsSinceEpoch}';
    } on PlatformException catch (e) {
      throw Exception('Error al escanear QR: $e');
    }
  }

  static Map<String, String> parseQRResult(String qrResult) {
    final parts = qrResult.split('|');
    return {
      'studentId': parts[0],
      'timestamp': parts.length > 1 ? parts[1] : DateTime.now().millisecondsSinceEpoch.toString(),
    };
  }

  // Validar que el QR sea de un alumno del grupo actual
  static bool validarAlumnoEnGrupo(String studentId, List<dynamic> alumnos) {
    final studentNumber = studentId.replaceAll('AL', '');
    return alumnos.any((alumno) => alumno.id.toString() == studentNumber);
  }
}