import 'package:flutter/material.dart';
import 'grupos_screen.dart';
import 'tareas_screen.dart';
import 'asistencias_screen.dart';
import '../screens/generarQrScreen.dart'; // NUEVO: Importar pantalla QR

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    print('🚀 HomeScreen construido');
    
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con título
              _buildHeader(),
              const SizedBox(height: 48.0),
              
              // Tarjetas de opciones
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Tarjeta Grupos
                      _buildOptionCard(
                        context: context,
                        title: 'Grupos',
                        subtitle: 'Gestiona tus grupos de estudiantes',
                        icon: Icons.group_rounded,
                        iconColor: Colors.blue,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const GruposScreen()),
                          );
                        },
                      ),
                      const SizedBox(height: 24.0),
                      
                      // Tarjeta Tareas
                      _buildOptionCard(
                        context: context,
                        title: 'Todas las Tareas',
                        subtitle: 'Revisa todas las tareas asignadas',
                        icon: Icons.assignment_turned_in_rounded,
                        iconColor: Colors.green,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const TareasScreen()),
                          );
                        },
                      ),
                      
                      const SizedBox(height: 24.0),
                      
                      // Tarjeta Asistencia
                      _buildOptionCard(
                        context: context,
                        title: 'Tomar Asistencia',
                        subtitle: 'Registra asistencia de estudiantes',
                        icon: Icons.assignment_ind_rounded,
                        iconColor: Colors.orange,
                        gradient: const LinearGradient(
                          colors: [Color(0xFFf46b45), Color(0xFFeea849)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        onTap: () {
                          print('DEBUG: Navegando a AsistenciaScreen');
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const AsistenciaScreen()),
                          );
                        },
                      ),

                      const SizedBox(height: 24.0),
                      
                      // NUEVO: Tarjeta Códigos QR
                      _buildOptionCard(
                        context: context,
                        title: 'Códigos QR',
                        subtitle: 'Generar y gestionar códigos QR para alumnos',
                        icon: Icons.qr_code_2_rounded,
                        iconColor: Colors.purple,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        onTap: () {
                          _mostrarOpcionesQR(context);
                        },
                      ),
                      
                      const SizedBox(height: 40.0), // Espacio antes del footer
                      
                      // Footer
                      _buildFooter(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // NUEVO: Diálogo para opciones QR
  void _mostrarOpcionesQR(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Sistema de Códigos QR',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Selecciona una opción:',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 16),
            
            // Opción 1: Generar QR
            _buildOpcionQR(
              context,
              icon: Icons.qr_code_2_rounded,
              title: 'Generar Códigos QR',
              subtitle: 'Crear códigos QR para todos los alumnos de un grupo',
              color: Colors.purple,
              onTap: () {
                Navigator.pop(context);
                _navegarAGenerarQR(context);
              },
            ),
            const SizedBox(height: 12),
            
            // Opción 2: Escanear QR
            _buildOpcionQR(
              context,
              icon: Icons.qr_code_scanner_rounded,
              title: 'Escanear Código QR',
              subtitle: 'Escanear código de alumno para registrar asistencia',
              color: Colors.blue,
              onTap: () {
                Navigator.pop(context);
                _navegarAEscanearQR(context);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  // NUEVO: Widget para opciones QR
  Widget _buildOpcionQR(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: color,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // NUEVO: Navegar a generar QR
  void _navegarAGenerarQR(BuildContext context) {
    // Primero navegar a grupos para seleccionar uno
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const GruposScreen(),
      ),
    ).then((_) {
      // Mostrar instrucción después de regresar de grupos
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mantén presionado un grupo y selecciona "Generar Códigos QR"'),
          backgroundColor: Colors.purple,
          duration: Duration(seconds: 4),
        ),
      );
    });
  }

  // NUEVO: Navegar a escanear QR
  void _navegarAEscanearQR(BuildContext context) {
    // Navegar directamente a asistencia donde está el escáner QR
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AsistenciaScreen(),
      ),
    ).then((_) {
      // Mostrar instrucción después de regresar
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona un grupo y usa el botón "Simular Escaneo QR"'),
          backgroundColor: Colors.blue,
          duration: Duration(seconds: 4),
        ),
      );
    });
  }
  
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Avatar o ícono de app
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            Icons.school_rounded,
            size: 32,
            color: Color(0xFF667eea),
          ),
        ),
        const SizedBox(height: 20),
        // Título
        const Text(
          'Sistema de Tareas',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        // Subtítulo
        Text(
          'Gestiona tus grupos, tareas y asistencias con QR',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: Colors.grey[600],
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildOptionCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Gradient gradient,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 25,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              // Ícono
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  size: 28,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 16),
              // Textos
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withOpacity(0.8),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              // Flecha indicadora
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Divider(
          color: Colors.grey[300],
          height: 1,
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.qr_code_2_rounded,
              size: 16,
              color: Colors.grey[500],
            ),
            const SizedBox(width: 8),
            Text(
              'Sistema Académico v2.0 con QR',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ],
    );
  }
}