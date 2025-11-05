using Microsoft.AspNetCore.Mvc;
using ApiTareas.Data;
using ApiTareas.Models;
using Microsoft.EntityFrameworkCore;

namespace ApiTareas.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class GruposController : ControllerBase
    {
        private readonly AppDbContext _context;

        public GruposController(AppDbContext context)
        {
            _context = context;
        }

        // GET: Obtener todos los grupos
        [HttpGet]
        public async Task<IActionResult> ObtenerGrupos()
        {
            var grupos = await _context.Grupos.Where(g => g.activo).ToListAsync();
            return Ok(grupos);
        }

        // GET: Obtener tareas de un grupo específico
        [HttpGet("{grupoId}/tareas")]
        public async Task<IActionResult> ObtenerTareasDelGrupo(int grupoId)
        {
            var tareas = await _context.Tareas
                .Where(t => t.grupo_id == grupoId)
                .ToListAsync();

            return Ok(tareas);
        }

        // GET: Obtener alumnos de un grupo específico
        [HttpGet("{grupoId}/alumnos")]
        public async Task<IActionResult> ObtenerAlumnosDelGrupo(int grupoId)
        {
            var alumnos = await _context.Alumnos
                .Where(a => a.grupo_id == grupoId && a.activo)
                .ToListAsync();

            return Ok(alumnos);
        }

        // GET: Obtener grupo por ID
        [HttpGet("{id}")]
        public async Task<IActionResult> ObtenerGrupo(int id)
        {
            var grupo = await _context.Grupos.FindAsync(id);
            if (grupo == null)
                return NotFound();

            return Ok(grupo);
        }

        [HttpDelete("{id}")]
        public async Task<IActionResult> BorrarGrupo(int id)
        {
            var grupo = await _context.Grupos.FindAsync(id);
            if (grupo == null)
                return NotFound();

            // Verificar si el grupo tiene tareas activas
            var tieneTareas = await _context.Tareas.AnyAsync(t => t.grupo_id == id && t.acepta_entrega);
            if (tieneTareas)
            {
                return BadRequest(new { message = "No se puede eliminar el grupo porque tiene tareas activas" });
            }

            grupo.activo = false;
            await _context.SaveChangesAsync();

            return Ok(new { message = "Grupo eliminado correctamente" });
        }

        [HttpPost]
        public async Task<IActionResult> CrearGrupo([FromBody] Grupos grupo)
        {
            try
            {
                _context.Grupos.Add(grupo);
                await _context.SaveChangesAsync();

                return Ok(grupo);
            }
            catch (Exception ex)
            {
                return BadRequest(new { message = "Error al crear grupo: " + ex.Message });
            }
        }
    }
}