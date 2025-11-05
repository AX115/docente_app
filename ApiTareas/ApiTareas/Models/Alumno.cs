namespace ApiTareas.Models
{
    public class Alumno
    {
        public int id { get; set; }
        public string nombre_completo { get; set; } = string.Empty;
        // public string? apellidos { get; set; }
        public string? matricula { get; set; }
        public int grupo_id { get; set; }
        public bool activo { get; set; } = true;
        public DateTime fecha_inscripcion { get; set; } = DateTime.Now;

        public ICollection<Asistencia>? Asistencias { get; set; }
    }
}