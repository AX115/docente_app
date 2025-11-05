using Microsoft.AspNetCore.Mvc;
using ApiTareas.Data;
using ApiTareas.Models;
using Microsoft.EntityFrameworkCore;

namespace ApiTareas.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class AlumnosController : ControllerBase
    {
        private readonly AppDbContext _context;

        public AlumnosController(AppDbContext context)
        {
            _context = context;
        }

        // GET: Obtener todos los alumnos
        [HttpGet]
        public async Task<IActionResult> ObtenerAlumnos()
        {
            var alumnos = await _context.Alumnos.Where(a => a.activo).ToListAsync();
            return Ok(alumnos);
        }

        // GET: Obtener alumno por ID
        [HttpGet("{id}")]
        public async Task<IActionResult> ObtenerAlumno(int id)
        {
            var alumno = await _context.Alumnos.FindAsync(id);
            if (alumno == null)
                return NotFound();

            return Ok(alumno);
        }

        // GET: Obtener alumnos por grupo
        [HttpGet("grupo/{grupoId}")]
        public async Task<IActionResult> ObtenerAlumnosPorGrupo(int grupoId)
        {
            var alumnos = await _context.Alumnos
                .Where(a => a.grupo_id == grupoId && a.activo)
                .ToListAsync();

            return Ok(alumnos);
        }

        // POST: Crear nuevo alumno (desde QR)
        [HttpPost]
        public async Task<IActionResult> CrearAlumno([FromBody] Alumno alumno)
        {
            try
            {
                // Validar que no exista matrícula duplicada en el mismo grupo
                if (!string.IsNullOrEmpty(alumno.matricula))
                {
                    var matriculaExistente = await _context.Alumnos
                        .AnyAsync(a => a.matricula == alumno.matricula &&
                                     a.grupo_id == alumno.grupo_id &&
                                     a.activo);

                    if (matriculaExistente)
                    {
                        return BadRequest(new { message = "La matrícula ya existe en este grupo" });
                    }
                }

                alumno.fecha_inscripcion = DateTime.Now;
                alumno.activo = true;

                _context.Alumnos.Add(alumno);
                await _context.SaveChangesAsync();

                return Ok(alumno);
            }
            catch (Exception ex)
            {
                return BadRequest(new { message = "Error al crear alumno: " + ex.Message });
            }
        }

        // PUT: Actualizar alumno
        [HttpPut("{id}")]
        public async Task<IActionResult> ActualizarAlumno(int id, [FromBody] Alumno alumnoActualizado)
        {
            try
            {
                var alumno = await _context.Alumnos.FindAsync(id);
                if (alumno == null)
                    return NotFound();

                alumno.nombre_completo = alumnoActualizado.nombre_completo;
                alumno.matricula = alumnoActualizado.matricula;
                // alumno.apellidos = alumnoActualizado.apellidos;
                alumno.grupo_id = alumnoActualizado.grupo_id;

                await _context.SaveChangesAsync();

                return Ok(alumno);
            }
            catch (Exception ex)
            {
                return BadRequest(new { message = "Error al actualizar alumno: " + ex.Message });
            }
        }

        // DELETE: Eliminar alumno (borrado lógico)
        [HttpDelete("{id}")]
        public async Task<IActionResult> EliminarAlumno(int id)
        {
            var alumno = await _context.Alumnos.FindAsync(id);
            if (alumno == null)
                return NotFound();

            alumno.activo = false;
            await _context.SaveChangesAsync();

            return Ok(new { message = "Alumno eliminado correctamente" });
        }

        // GET: Verificar si matrícula existe en grupo
        [HttpGet("verificar-matricula")]
        public async Task<IActionResult> VerificarMatricula([FromQuery] string matricula, [FromQuery] int grupoId)
        {
            var existe = await _context.Alumnos
                .AnyAsync(a => a.matricula == matricula &&
                             a.grupo_id == grupoId &&
                             a.activo);

            return Ok(new { existe = existe });
        }
    }
}