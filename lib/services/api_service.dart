import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/grupo.dart';
import '../models/tarea.dart';
import '../models/asistencia.dart';
import '../models/alumno.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:5141/api';
  static const Duration timeoutDuration = Duration(seconds: 30);

  // Headers comunes
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ========== GRUPOS ==========

  // GET: Obtener todos los grupos
  static Future<List<Grupo>> getGrupos() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/grupos'),
        headers: headers,
      ).timeout(timeoutDuration);

      print('🔍 GET Grupos - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Grupo.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar grupos: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error en getGrupos: $e');
      rethrow;
    }
  }

  // GET: Obtener grupo por ID
  static Future<Grupo> getGrupoPorId(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/grupos/$id'),
        headers: headers,
      ).timeout(timeoutDuration);

      print('🔍 GET Grupo por ID - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        return Grupo.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('Grupo no encontrado');
      } else {
        throw Exception('Error al cargar grupo: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error en getGrupoPorId: $e');
      rethrow;
    }
  }

  // POST: Crear grupo
  static Future<Grupo> crearGrupo(Grupo grupo) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/grupos'),
        headers: headers,
        body: json.encode({
          'nombre_grupo': grupo.nombreGrupo,
          'grado': grupo.grado,
          'turno': grupo.turno,
          'docente_titular': grupo.docenteTitular,
          'salon': grupo.salon,
          'alumnos_inscritos': grupo.alumnosInscritos,
        }),
      ).timeout(timeoutDuration);

      print('📝 POST Crear Grupo - Status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        try {
          return Grupo.fromJson(json.decode(response.body));
        } catch (e) {
          throw Exception('Error al procesar respuesta del servidor');
        }
      } else {
        String errorMessage = 'Error al crear grupo';
        
        try {
          if (response.body.isNotEmpty) {
            final errorData = json.decode(response.body);
            errorMessage = errorData['message'] ?? errorData['title'] ?? errorMessage;
          } else {
            errorMessage = 'Error ${response.statusCode}: ${response.reasonPhrase ?? 'Error del servidor'}';
          }
        } catch (e) {
          errorMessage = 'Error ${response.statusCode}: ${response.reasonPhrase ?? 'Error del servidor'}';
        }
        
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ Error en crearGrupo: $e');
      rethrow;
    }
  }

  // DELETE: Borrar grupo
  static Future<void> borrarGrupo(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/grupos/$id'),
        headers: headers,
      ).timeout(timeoutDuration);

      print('🗑️ DELETE Grupo - Status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        return;
      } else {
        try {
          if (response.body.isNotEmpty) {
            final error = json.decode(response.body);
            throw Exception(error['message'] ?? 'Error al borrar grupo');
          } else {
            throw Exception('Error ${response.statusCode} al borrar grupo');
          }
        } catch (e) {
          throw Exception('Error ${response.statusCode} al borrar grupo');
        }
      }
    } catch (e) {
      print('❌ Error en borrarGrupo: $e');
      rethrow;
    }
  }

  // ========== ALUMNOS ==========

  // GET: Obtener alumnos por grupo
  static Future<List<Alumno>> getAlumnosPorGrupo(int grupoId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/grupos/$grupoId/alumnos'),
        headers: headers,
      ).timeout(timeoutDuration);

      print('🔍 GET Alumnos por Grupo - Status: ${response.statusCode}');
      print('📡 URL: $baseUrl/grupos/$grupoId/alumnos');

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Alumno.fromJson(json)).toList();
      } else if (response.statusCode == 404) {
        throw Exception('No se encontraron alumnos para este grupo');
      } else {
        throw Exception('Error ${response.statusCode} al cargar alumnos');
      }
    } catch (e) {
      print('❌ Error en getAlumnosPorGrupo: $e');
      rethrow;
    }
  }

  // NUEVO: POST: Crear alumno
  static Future<Alumno> crearAlumno(Alumno alumno) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/alumnos'),
        headers: headers,
        body: json.encode(alumno.toJson()),
      ).timeout(timeoutDuration);

      print('📝 POST Crear Alumno - Status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Alumno.fromJson(json.decode(response.body));
      } else {
        throw Exception('Error al crear alumno: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error en crearAlumno: $e');
      rethrow;
    }
  }

  // GET: Verificar si matrícula ya existe en el grupo
  static Future<bool> verificarMatriculaEnGrupo(String matricula, int grupoId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/alumnos/verificar-matricula?matricula=$matricula&grupoId=$grupoId'),
        headers: headers,
      ).timeout(timeoutDuration);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData['existe'] ?? false;
      }
      return false;
    } catch (e) {
      print('❌ Error en verificarMatriculaEnGrupo: $e');
      return false;
    }
  }

  // ========== TAREAS ==========

  // GET: Obtener tareas (con filtro opcional por grupo)
  static Future<List<Tarea>> getTareas({int? grupoId}) async {
    try {
      String url = '$baseUrl/tareas';
      if (grupoId != null) {
        url += '?grupoId=$grupoId';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      ).timeout(timeoutDuration);

      print('🔍 GET Tareas - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Tarea.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar tareas: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error en getTareas: $e');
      rethrow;
    }
  }

  // GET: Obtener tareas de un grupo específico
  static Future<List<Tarea>> getTareasPorGrupo(int grupoId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/grupos/$grupoId/tareas'),
        headers: headers,
      ).timeout(timeoutDuration);

      print('🔍 GET Tareas por Grupo - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Tarea.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar tareas del grupo: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error en getTareasPorGrupo: $e');
      rethrow;
    }
  }

  // POST: Crear tarea
  static Future<Tarea> crearTarea(Tarea tarea) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/tareas'),
        headers: headers,
        body: json.encode(tarea.toJson()),
      ).timeout(timeoutDuration);

      print('📝 POST Crear Tarea - Status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Tarea.fromJson(json.decode(response.body));
      } else {
        throw Exception('Error al crear tarea: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error en crearTarea: $e');
      rethrow;
    }
  }

  // PUT: Editar tarea
  static Future<Tarea> editarTarea(int id, Tarea tarea) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/tareas/$id'),
        headers: headers,
        body: json.encode(tarea.toJson()),
      ).timeout(timeoutDuration);

      print('✏️ PUT Editar Tarea - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        return Tarea.fromJson(json.decode(response.body));
      } else {
        throw Exception('Error al editar tarea: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error en editarTarea: $e');
      rethrow;
    }
  }

  // DELETE: Borrar tarea
  static Future<void> borrarTarea(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/tareas/$id'),
        headers: headers,
      ).timeout(timeoutDuration);

      print('🗑️ DELETE Tarea - Status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        return;
      } else {
        try {
          if (response.body.isNotEmpty) {
            final error = json.decode(response.body);
            throw Exception(error['message'] ?? 'Error al borrar tarea');
          } else {
            throw Exception('Error ${response.statusCode} al borrar tarea');
          }
        } catch (e) {
          throw Exception('Error ${response.statusCode} al borrar tarea');
        }
      }
    } catch (e) {
      print('❌ Error en borrarTarea: $e');
      rethrow;
    }
  }

  // ========== ASISTENCIAS ==========

  // GET: Obtener asistencias por grupo y fecha - VERSIÓN MEJORADA
  static Future<List<Asistencia>> getAsistenciasPorGrupoYFecha(int grupoId, DateTime fecha) async {
    try {
      final fechaStr = "${fecha.year}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}";
      
      // Probar ambos endpoints: singular y plural
      final endpoints = [
        '$baseUrl/asistencia/grupo/$grupoId?fecha=$fechaStr',  // singular
        '$baseUrl/asistencias/grupo/$grupoId?fecha=$fechaStr', // plural
      ];

      for (final endpoint in endpoints) {
        try {
          print('🔍 GET Asistencias - Probando: $endpoint');
          final response = await http.get(
            Uri.parse(endpoint),
            headers: headers,
          ).timeout(const Duration(seconds: 5));

          print('📡 GET Asistencias - Status: ${response.statusCode}');

          if (response.statusCode == 200) {
            final List<dynamic> jsonData = json.decode(response.body);
            print('✅ Asistencias cargadas correctamente desde: $endpoint');
            return jsonData.map((json) => Asistencia.fromJson(json)).toList();
          } else if (response.statusCode == 404) {
            print('ℹ️ No hay asistencias en: $endpoint');
            continue; // Probar siguiente endpoint
          }
        } catch (e) {
          print('❌ Error con endpoint $endpoint: $e');
          continue;
        }
      }

      // Si todos los endpoints fallan, retornar lista vacía
      print('ℹ️ No se encontraron asistencias en ningún endpoint');
      return [];
    } catch (e) {
      print('❌ Error en getAsistenciasPorGrupoYFecha: $e');
      rethrow;
    }
  }

  // POST: Registrar asistencias en lote - VERSIÓN FINAL
  static Future<void> registrarAsistenciasLote(List<Asistencia> asistencias) async {
    try {
      print('🎯 ========== INICIO DEBUG ASISTENCIAS ==========');
      print('📝 POST Asistencias Lote - Cantidad: ${asistencias.length}');
      
      final url = '$baseUrl/asistencia';
      print('🌐 URL: $url');

      final List<Map<String, dynamic>> requestBody = asistencias.map((asistencia) {
        return {
          'alumno_id': asistencia.alumno_id,
          'grupo_id': asistencia.grupo_id,
          'fecha': _formatDateForApi(asistencia.fecha),
          'estado': asistencia.estado,
          'observaciones': asistencia.observaciones,
        };
      }).toList();

      print('📦 JSON a enviar:');
      final prettyJson = JsonEncoder.withIndent('  ').convert(requestBody);
      print(prettyJson);

      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: json.encode(requestBody),
      ).timeout(timeoutDuration);

      print('📡 RESPUESTA DEL SERVIDOR:');
      print('   Status Code: ${response.statusCode}');
      print('   Body: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ ÉXITO: Asistencias guardadas correctamente');
        return;
      } else {
        throw Exception('Error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('💀 ERROR CRÍTICO: $e');
      rethrow;
    } finally {
      print('🎯 ========== FIN DEBUG ASISTENCIAS ==========');
    }
  }

  // POST: Registrar asistencia individual por QR
  static Future<void> registrarAsistenciaQR(Map<String, dynamic> asistencia) async {
    try {
      print('🎯 REGISTRANDO ASISTENCIA QR');
      print('📦 Datos: $asistencia');

      final response = await http.post(
        Uri.parse('$baseUrl/asistencia'),
        headers: headers,
        body: json.encode([asistencia]), // Enviar como lista para compatibilidad
      ).timeout(timeoutDuration);

      print('📡 Respuesta QR - Status: ${response.statusCode}');
      print('📡 Body: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ Asistencia QR registrada correctamente');
        return;
      } else {
        throw Exception('Error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('❌ Error en registrarAsistenciaQR: $e');
      rethrow;
    }
  }

  // ========== MÉTODOS DE UTILIDAD ==========

  // Método auxiliar para formatear fecha en formato YYYY-MM-DD
  static String _formatDateForApi(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  // Método para probar endpoints de asistencias
  static Future<void> probarEndpointsAsistencias() async {
    final grupoId = 1;
    final fecha = DateTime.now();
    final fechaStr = _formatDateForApi(fecha);
    
    final endpoints = [
      '$baseUrl/asistencia/grupo/$grupoId?fecha=$fechaStr',
      '$baseUrl/asistencias/grupo/$grupoId?fecha=$fechaStr',
      '$baseUrl/asistencia/grupo/$grupoId/fecha/$fechaStr',
    ];
    
    print('🧪 PROBANDO ENDPOINTS DE ASISTENCIAS:');
    
    for (final endpoint in endpoints) {
      try {
        print('🔍 Probando: $endpoint');
        final response = await http.get(
          Uri.parse(endpoint), 
          headers: headers
        ).timeout(const Duration(seconds: 5));
        
        print('   Status: ${response.statusCode}');
        
        if (response.statusCode == 200) {
          print('   ✅ FUNCIONA!');
          final data = json.decode(response.body);
          print('   Datos: ${data.length} registros');
        } else if (response.statusCode == 404) {
          print('   ❌ No encontrado (404)');
        } else {
          print('   ⚠️ Status inesperado: ${response.statusCode}');
        }
      } catch (e) {
        print('   💀 Error: $e');
      }
      print('   ---');
    }
  }

  // Verificar conexión con el servidor
  static Future<bool> verificarConexion() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/grupos'),
        headers: headers,
      ).timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      print('❌ Error de conexión: $e');
      return false;
    }
  }

  // Procesar error genérico
  static String procesarError(dynamic error) {
    if (error is Exception) {
      return error.toString().replaceAll('Exception: ', '');
    }
    return 'Error desconocido: $error';
  }
}