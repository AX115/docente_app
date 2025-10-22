namespace ApiTareas.Models
{
    public class Grupos
    {
        public int id { get; set; }
        public string nombre_grupo { get; set; } = string.Empty;
        public int? alumnos_inscritos { get; set; }
        public string grado { get; set; } = string.Empty;
        public string turno { get; set; } = string.Empty;
        public string? docente_titular { get; set; } = string.Empty;
        public string salon { get; set; } = string.Empty;
        public bool activo { get; set; } = true;
        public DateTime fecha_creacion { get; set; } = DateTime.Now;
    }
}