namespace ApiTareas.Models
{
    public class Tarea
    {
        public int id { get; set; }
        public string titulo { get; set; } = string.Empty;
        public string? descripcion { get; set; }
        public DateTime? fecha_limite { get; set; }
        public int grupo_id { get; set; }
        public bool acepta_entrega { get; set; } = true;
        public string estado { get; set; } = "Pendiente"; //Pendiente/Entregada
        public DateTime fecha_creacion { get; set; } = DateTime.Now;
        public decimal? calificacion { get; set; } 
    }
}
