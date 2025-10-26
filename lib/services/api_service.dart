import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/grupo.dart';
import '../models/tarea.dart';
import '../models/asistencia.dart';
import '../models/alumno.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:5141/api';

  // Headers comunes
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // GET: Obtener todos los grupos
  static Future<List<Grupo>> getGrupos() async {
    final response = await http.get(
      Uri.parse('$baseUrl/grupos'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((json) => Grupo.fromJson(json)).toList();
    } else {
      throw Exception('Error al cargar grupos: ${response.statusCode}');
    }
  }

  // POST: Crear grupo
  static Future<Grupo> crearGrupo(Grupo grupo) async {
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
    );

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
  }

  // DELETE: Borrar grupo
  static Future<void> borrarGrupo(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/grupos/$id'),
      headers: headers,
    );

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
  }

  // GET: Obtener tareas (con filtro opcional por grupo)
  static Future<List<Tarea>> getTareas({int? grupoId}) async {
    String url = '$baseUrl/tareas';
    if (grupoId != null) {
      url += '?grupoId=$grupoId';
    }

    final response = await http.get(
      Uri.parse(url),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((json) => Tarea.fromJson(json)).toList();
    } else {
      throw Exception('Error al cargar tareas: ${response.statusCode}');
    }
  }

  // GET: Obtener tareas de un grupo específico
  static Future<List<Tarea>> getTareasPorGrupo(int grupoId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/grupos/$grupoId/tareas'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((json) => Tarea.fromJson(json)).toList();
    } else {
      throw Exception('Error al cargar tareas del grupo: ${response.statusCode}');
    }
  }

  // POST: Crear tarea
  static Future<Tarea> crearTarea(Tarea tarea) async {
    final response = await http.post(
      Uri.parse('$baseUrl/tareas'),
      headers: headers,
      body: json.encode(tarea.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Tarea.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al crear tarea: ${response.statusCode}');
    }
  }

  // PUT: Editar tarea
  static Future<Tarea> editarTarea(int id, Tarea tarea) async {
    final response = await http.put(
      Uri.parse('$baseUrl/tareas/$id'),
      headers: headers,
      body: json.encode(tarea.toJson()),
    );

    if (response.statusCode == 200) {
      return Tarea.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al editar tarea: ${response.statusCode}');
    }
  }

  // DELETE: Borrar tarea
  static Future<void> borrarTarea(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/tareas/$id'),
      headers: headers,
    );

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
  }

  // GET: Obtener alumnos por grupo
  static Future<List<Alumno>> getAlumnosPorGrupo(int grupoId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/asistencias/alumnos/grupo/$grupoId'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((json) => Alumno.fromJson(json)).toList();
    } else {
      throw Exception('Error al cargar alumnos: ${response.statusCode}');
    }
  }

  // GET: Obtener asistencias por grupo y fecha
  static Future<List<Asistencia>> getAsistenciasPorGrupoYFecha(int grupoId, DateTime fecha) async {
    final response = await http.get(
      Uri.parse('$baseUrl/asistencias/grupo/$grupoId?fecha=${fecha.toIso8601String()}'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((json) => Asistencia.fromJson(json)).toList();
    } else {
      throw Exception('Error al cargar asistencias: ${response.statusCode}');
    }
  }

  // POST: Registrar asistencia individual
  static Future<Asistencia> registrarAsistencia(Asistencia asistencia) async {
    final response = await http.post(
      Uri.parse('$baseUrl/asistencias'),
      headers: headers,
      body: json.encode(asistencia.toJson()),
    );

    if (response.statusCode == 200) {
      return Asistencia.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al registrar asistencia: ${response.statusCode}');
    }
  }

  // POST: Registrar asistencias en lote
  static Future<void> registrarAsistenciasLote(List<Asistencia> asistencias) async {
    final response = await http.post(
      Uri.parse('$baseUrl/asistencias/lote'),
      headers: headers,
      body: json.encode(asistencias.map((a) => a.toJson()).toList()),
    );

    if (response.statusCode != 200) {
      throw Exception('Error al registrar asistencias: ${response.statusCode}');
    }
  }
}