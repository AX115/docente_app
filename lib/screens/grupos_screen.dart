import 'package:flutter/material.dart';
import '../models/grupo.dart';
import '../services/api_service.dart';
import '../screens/tareas_screen.dart';
import '../screens/asistencias_screen.dart';
import '../screens/generarQrScreen.dart';
import '../screens/agregarAlumnoQr_screen.dart';
import '../widgets/grupo_card.dart';

class GruposScreen extends StatefulWidget {
  const GruposScreen({super.key});

  @override
  State<GruposScreen> createState() => _GruposScreenState();
}

class _GruposScreenState extends State<GruposScreen> {
  List<Grupo> grupos = [];
  bool isLoading = true;
  String error = '';

  @override
  void initState() {
    super.initState();
    _cargarGrupos();
  }

  Future<void> _cargarGrupos() async {
    try {
      final listaGrupos = await ApiService.getGrupos();
      setState(() {
        grupos = listaGrupos;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> _crearGrupo() async {
    final nombreController = TextEditingController();
    final gradoController = TextEditingController();
    final turnoController = TextEditingController();
    final docenteController = TextEditingController();
    final salonController = TextEditingController();
    final alumnosController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Crear Nuevo Grupo',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del grupo',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.group),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa un nombre para el grupo';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: gradoController,
                decoration: const InputDecoration(
                  labelText: 'Grado',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.school),
                  hintText: 'Ej: 5to, 6to',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: turnoController,
                decoration: const InputDecoration(
                  labelText: 'Turno',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.access_time),
                  hintText: 'Ej: Matutino, Vespertino',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: docenteController,
                decoration: const InputDecoration(
                  labelText: 'Docente titular',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: salonController,
                decoration: const InputDecoration(
                  labelText: 'Salón',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.meeting_room),
                  hintText: 'Ej: Aula 101',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: alumnosController,
                decoration: const InputDecoration(
                  labelText: 'Alumnos inscritos',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.people),
                  hintText: 'Ej: 25',
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nombreController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('El nombre del grupo es obligatorio'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              try {
                final nuevoGrupo = Grupo(
                  id: 0,
                  nombreGrupo: nombreController.text,
                  grado: gradoController.text,
                  turno: turnoController.text,
                  docenteTitular: docenteController.text.isEmpty ? null : docenteController.text,
                  salon: salonController.text,
                  alumnosInscritos: alumnosController.text.isEmpty ? null : int.tryParse(alumnosController.text),
                  activo: true,
                  fechaCreacion: DateTime.now(),
                );

                await ApiService.crearGrupo(nuevoGrupo);
                Navigator.pop(context);
                _cargarGrupos();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Grupo creado correctamente'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error al crear grupo: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF11998e),
              foregroundColor: Colors.white,
            ),
            child: const Text('Crear Grupo'),
          ),
        ],
      ),
    );
  }

  Future<void> _borrarGrupo(Grupo grupo) async {
    final confirmacion = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Grupo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¿Estás seguro de que quieres eliminar el grupo?',
              style: TextStyle(
                color: Colors.grey[700],
              ),
            ),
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
                    grupo.nombreGrupo,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('${grupo.grado} • ${grupo.turno}'),
                  if (grupo.docenteTitular != null)
                    Text('Docente: ${grupo.docenteTitular}'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Esta acción no se puede deshacer',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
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
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmacion == true) {
      try {
        await ApiService.borrarGrupo(grupo.id);
        _cargarGrupos();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Grupo eliminado correctamente'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al eliminar grupo: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _mostrarOpcionesGrupo(Grupo grupo) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Opción: Ver Tareas
            ListTile(
              leading: const Icon(Icons.assignment, color: Colors.blue),
              title: const Text('Ver Tareas'),
              subtitle: const Text('Gestionar tareas del grupo'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TareasScreen(grupoId: grupo.id),
                  ),
                );
              },
            ),
            
            // Opción: Tomar Asistencia
            ListTile(
              leading: const Icon(Icons.people_alt, color: Colors.green),
              title: const Text('Tomar Asistencia'),
              subtitle: const Text('Registrar asistencia de alumnos'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AsistenciaScreen(
                      grupoId: grupo.id,
                      nombreGrupo: grupo.nombreGrupo,
                    ),
                  ),
                );
              },
            ),
            
            // NUEVO: Opción Agregar Alumnos con QR
            ListTile(
              leading: const Icon(Icons.person_add_alt_1, color: Colors.purple),
              title: const Text('Agregar Alumnos con QR'),
              subtitle: const Text('Escanear códigos QR para agregar alumnos'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AgregarAlumnoQRScreen(
                      grupoId: grupo.id,
                      nombreGrupo: grupo.nombreGrupo,
                    ),
                  ),
                );
              },
            ),
            
            // Opción: Generar Códigos QR
            ListTile(
              leading: const Icon(Icons.qr_code_2_rounded, color: Colors.orange),
              title: const Text('Generar Códigos QR'),
              subtitle: const Text('Crear códigos QR para alumnos'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => GenerarQRScreen(grupoId: grupo.id),
                  ),
                );
              },
            ),
            
            // Opción: Eliminar Grupo
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Eliminar Grupo'),
              subtitle: const Text('Eliminar permanentemente'),
              onTap: () {
                Navigator.pop(context);
                _borrarGrupo(grupo);
              },
            ),
            
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Mis Grupos',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF11998e),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: _crearGrupo,
            tooltip: 'Crear grupo',
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _cargarGrupos,
            tooltip: 'Actualizar',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _crearGrupo,
        backgroundColor: const Color(0xFF11998e),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_rounded),
      ),
      body: isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF11998e)),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Cargando grupos...',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
          : error.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error al cargar grupos',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        error,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey[500],
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Reintentar'),
                        onPressed: _cargarGrupos,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF11998e),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : grupos.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.group_off_rounded,
                            size: 80,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No hay grupos disponibles',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Crea tu primer grupo para comenzar',
                            style: TextStyle(
                              color: Colors.grey[500],
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Crear Primer Grupo'),
                            onPressed: _crearGrupo,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF11998e),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _cargarGrupos,
                      color: const Color(0xFF11998e),
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        itemCount: grupos.length,
                        itemBuilder: (context, index) {
                          final grupo = grupos[index];
                          return GrupoCard(
                            grupo: grupo,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TareasScreen(grupoId: grupo.id),
                                ),
                              );
                            },
                            onLongPress: () => _mostrarOpcionesGrupo(grupo),
                          );
                        },
                      ),
                    ),
    );
  }
}