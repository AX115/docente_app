import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'api_service.dart';
import '../models/alumno.dart';
import '../models/asistencia.dart';

class QRService {
  static MobileScannerController? scannerController;

  /* // Escanear QR para añadir alumno
  static Future<String?> scanQRForAlumno() async {
    try {
      await Future.delayed(const Duration(seconds: 2));
      
      // Simular diferentes códigos QR para testing
      final testQRs = [
        'MAT2024001|Juan Pérez García',
        'MAT2024002|María López Hernández',
        'MAT2024003|Carlos Rodríguez Martínez',
        'MAT2024004|Ana García López',
        'MAT2024005|Pedro Martínez Sánchez'
      ];
      
      final randomIndex = DateTime.now().millisecond % testQRs.length;
      
      return testQRs[randomIndex];
    } on PlatformException catch (e) {
      throw Exception('Error al escanear QR: $e');
    }
  } */

  // Escanear QR real con la cámara (para asistencia)
  static Future<String?> scanQR() async {
    try {
      await Future.delayed(const Duration(seconds: 2));
      
      // Simular diferentes IDs de alumnos para testing
      final testStudents = ['AL001', 'AL002', 'AL003', 'AL004', 'AL005'];
      final randomIndex = DateTime.now().millisecond % testStudents.length;
      
      return '${testStudents[randomIndex]}|${DateTime.now().millisecondsSinceEpoch}';
    } on PlatformException catch (e) {
      throw Exception('Error al escanear QR: $e');
    }
  }

  // Parsear resultado del QR para alumno
  static Map<String, String> parseQRAlumnoResult(String qrResult) {
    final parts = qrResult.split('|');
    return {
      'matricula': parts[0],
      'nombre': parts.length > 1 ? parts[1] : 'Alumno',
    };
  }

  // Validar formato del QR para alumno
  static bool isValidQRAlumnoData(String qrData) {
    final parts = qrData.split('|');
    return parts.isNotEmpty && parts[0].isNotEmpty;
  }

  // Registrar nuevo alumno desde QR
  static Future<Alumno> registrarAlumnoDesdeQR({
    required String qrData,
    required int grupoId,
  }) async {
    try {
      // Validar formato del QR
      if (!isValidQRAlumnoData(qrData)) {
        throw Exception('Formato de QR inválido');
      }

      // Parsear datos del QR
      final qrInfo = parseQRAlumnoResult(qrData);
      final matricula = qrInfo['matricula']!;
      final nombre = qrInfo['nombre']!;

      // Verificar si la matrícula ya existe en el grupo
      final existeMatricula = await ApiService.verificarMatriculaEnGrupo(matricula, grupoId);
      if (existeMatricula) {
        throw Exception('La matrícula $matricula ya existe en este grupo');
      }

      // Crear objeto alumno
      final nuevoAlumno = Alumno(
        id: 0,
        grupoId: grupoId,
        nombreCompleto: nombre,
        matricula: matricula,
        activo: true,
        fechaInscripcion: DateTime.now(),
      );

      // Guardar en la API
      final alumnoCreado = await ApiService.crearAlumno(nuevoAlumno);
      
      print('✅ Alumno registrado desde QR: $nombre ($matricula)');
      return alumnoCreado;
    } catch (e) {
      print('❌ Error al registrar alumno desde QR: $e');
      rethrow;
    }
  }

  // Parsear resultado del QR para asistencia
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

      // Pasar lista de objetos Asistencia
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