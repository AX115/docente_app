using Microsoft.AspNetCore.Mvc;
using ApiTareas.Data;
using ApiTareas.Models;
using Microsoft.EntityFrameworkCore;

namespace ApiTareas.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class AsistenciasController : ControllerBase
    {
        private readonly AppDbContext _context;

        public AsistenciasController(AppDbContext context)
        {
            _context = context;
        }

        // GET: Obtener asistencias por grupo y fecha
        [HttpGet("grupo/{grupoId}")]
        public async Task<IActionResult> ObtenerAsistenciasPorGrupoYFecha(int grupoId, [FromQuery] DateTime fecha)
        {
            var asistencias = await _context.Asistencias
                .Include(a => a.Alumno)
                .Where(a => a.grupo_id == grupoId && a.fecha.Date == fecha.Date)
                .ToListAsync();

            return Ok(asistencias);
        }

        // POST: Registrar/Actualizar asistencia individual
        [HttpPost]
        public async Task<IActionResult> RegistrarAsistencia([FromBody] Asistencia asistencia)
        {
            // Validar que el alumno existe y pertenece al grupo
            var alumno = await _context.Alumnos
                .FirstOrDefaultAsync(a => a.id == asistencia.alumno_id && a.grupo_id == asistencia.grupo_id);

            if (alumno == null)
                return BadRequest("El alumno no existe o no pertenece al grupo");

            // Verificar si ya existe registro para este alumno en la misma fecha
            var asistenciaExistente = await _context.Asistencias
                .FirstOrDefaultAsync(a => a.alumno_id == asistencia.alumno_id &&
                                        a.grupo_id == asistencia.grupo_id &&
                                        a.fecha.Date == asistencia.fecha.Date);

            if (asistenciaExistente != null)
            {
                // Actualizar asistencia existente
                asistenciaExistente.estado = asistencia.estado;
                asistenciaExistente.observaciones = asistencia.observaciones;
            }
            else
            {
                // Crear nueva asistencia
                _context.Asistencias.Add(asistencia);
            }

            await _context.SaveChangesAsync();
            return Ok(asistenciaExistente ?? asistencia);
        }

        // POST: Registrar asistencias en lote (todo el grupo)
        [HttpPost("lote")]
        public async Task<IActionResult> RegistrarAsistenciasLote([FromBody] List<Asistencia> asistencias)
        {
            if (!asistencias.Any())
                return BadRequest("No se proporcionaron asistencias");

            var grupoId = asistencias.First().grupo_id;
            var fecha = asistencias.First().fecha;

            // Validar que todas las asistencias sean del mismo grupo y fecha
            if (asistencias.Any(a => a.grupo_id != grupoId || a.fecha.Date != fecha.Date))
                return BadRequest("Todas las asistencias deben ser del mismo grupo y fecha");

            foreach (var asistencia in asistencias)
            {
                var asistenciaExistente = await _context.Asistencias
                    .FirstOrDefaultAsync(a => a.alumno_id == asistencia.alumno_id &&
                                            a.grupo_id == asistencia.grupo_id &&
                                            a.fecha.Date == asistencia.fecha.Date);

                if (asistenciaExistente != null)
                {
                    asistenciaExistente.estado = asistencia.estado;
                    asistenciaExistente.observaciones = asistencia.observaciones;
                }
                else
                {
                    _context.Asistencias.Add(asistencia);
                }
            }

            await _context.SaveChangesAsync();
            return Ok(new { mensaje = "Asistencias registradas correctamente", count = asistencias.Count });
        }

        // GET: Obtener alumnos por grupo
        [HttpGet("alumnos/grupo/{grupoId}")]
        public async Task<IActionResult> ObtenerAlumnosPorGrupo(int grupoId)
        {
            var alumnos = await _context.Alumnos
                .Where(a => a.grupo_id == grupoId && a.activo)
                .OrderBy(a => a.nombre_completo)
                .ToListAsync();

            return Ok(alumnos);
        }
    }
}