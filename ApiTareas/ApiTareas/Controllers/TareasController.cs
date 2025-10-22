using Microsoft.AspNetCore.Mvc;
using ApiTareas.Data;
using ApiTareas.Models;
using Microsoft.EntityFrameworkCore;

namespace ApiTareas.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class TareasController : ControllerBase
    {
        private readonly AppDbContext _context;

        public TareasController(AppDbContext context)
        {
            _context = context;
        }

        // GET: Obtener todas las tareas (con filtro opcional por grupo)
        [HttpGet]
        public async Task<IActionResult> ObtenerTareas([FromQuery] int? grupoId = null)
        {
            IQueryable<Tarea> query = _context.Tareas;

            if (grupoId.HasValue)
            {
                query = query.Where(t => t.grupo_id == grupoId.Value);
            }

            var tareas = await query.ToListAsync();
            return Ok(tareas);
        }

        // GET: Obtener tarea por ID
        [HttpGet("{id}")]
        public async Task<IActionResult> ObtenerTarea(int id)
        {
            var tarea = await _context.Tareas.FindAsync(id);
            if (tarea == null)
                return NotFound();

            return Ok(tarea);
        }

        // POST: Crear tarea
        [HttpPost]
        public async Task<IActionResult> CrearTarea([FromBody] Tarea tarea)
        {
            // Validar que el grupo existe
            var grupoExiste = await _context.Grupos.AnyAsync(g => g.id == tarea.grupo_id);
            if (!grupoExiste)
                return BadRequest("El grupo especificado no existe");

            _context.Tareas.Add(tarea);
            await _context.SaveChangesAsync();
            return Ok(tarea);
        }

        // PUT: Editar tarea
        // PUT: Editar tarea
        [HttpPut("{id}")]
        public async Task<IActionResult> EditarTarea(int id, [FromBody] Tarea tareaActualizada)
        {
            var tarea = await _context.Tareas.FindAsync(id);
            if (tarea == null)
                return NotFound();

            tarea.titulo = tareaActualizada.titulo;
            tarea.descripcion = tareaActualizada.descripcion;
            tarea.fecha_limite = tareaActualizada.fecha_limite;
            tarea.grupo_id = tareaActualizada.grupo_id;
            tarea.acepta_entrega = tareaActualizada.acepta_entrega;
            tarea.estado = tareaActualizada.estado;
            tarea.calificacion = tareaActualizada.calificacion; // NUEVA LÍNEA

            await _context.SaveChangesAsync();
            return Ok(tarea);
        }

        // DELETE: Borrar tarea (con validación)
        [HttpDelete("{id}")]
        public async Task<IActionResult> BorrarTarea(int id)
        {
            var tarea = await _context.Tareas.FindAsync(id);
            if (tarea == null)
                return NotFound();

            // Validar si la tarea ya no acepta entregas
            if (!tarea.acepta_entrega)
            {
                return BadRequest("No se puede borrar la tarea porque ya no acepta entregas");
            }

            _context.Tareas.Remove(tarea);
            await _context.SaveChangesAsync();
            return Ok(new { mensaje = "Tarea eliminada correctamente" });
        }
    }
}
