import 'package:flutter/material.dart';
import 'grupos_screen.dart';
import 'tareas_screen.dart';
import '../screens/asistencias_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    print('🚀 HomeScreen construido'); // DEBUG
    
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
              
              // Tarjetas de opciones - CORREGIDO
              Expanded(
                child: SingleChildScrollView( // ← AGREGADO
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
                      
                      // Tarjeta Asistencia - AHORA SÍ DEBERÍA APARECER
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
                          print('DEBUG: Navegando a AsistenciaScreen'); // DEBUG
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const AsistenciaScreen()),
                          );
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

  // Los métodos _buildHeader, _buildOptionCard y _buildFooter permanecen igual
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
          'Gestiona tus grupos y tareas académicas',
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
              Icons.lightbulb_outline_rounded,
              size: 16,
              color: Colors.grey[500],
            ),
            const SizedBox(width: 8),
            Text(
              'Sistema Académico v1.0',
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