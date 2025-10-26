namespace ApiTareas.Models
{
    public class Asistencia
    {
        public int id { get; set; }
        public int grupo_id { get; set; }
        public int alumno_id { get; set; }
        public DateTime fecha { get; set; }
        public string estado { get; set; } = "Presente";
        public string? observaciones { get; set; }
        public DateTime fecha_creacion { get; set; } = DateTime.Now;

        public Alumno? Alumno { get; set; }
    }
}