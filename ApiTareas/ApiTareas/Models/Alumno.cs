namespace ApiTareas.Models
{
    public class Alumno
    {
        public int id { get; set; }
        public string nombre { get; set; } = string.Empty;
        public string? apellidos { get; set; }
        public string? matricula { get; set; }
        public int grupo_id { get; set; }
        public bool activo { get; set; } = true;
        public DateTime fecha_creacion { get; set; } = DateTime.Now;

        public ICollection<Asistencia>? Asistencias { get; set; }
    }
}