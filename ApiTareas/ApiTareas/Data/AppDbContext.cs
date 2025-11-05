using ApiTareas.Models;
using Microsoft.EntityFrameworkCore;

namespace ApiTareas.Data
{
    public class AppDbContext : DbContext
    {
        public AppDbContext(DbContextOptions<AppDbContext> options)
            : base(options)
        {
        }

        public DbSet<Tarea> Tareas { get; set; }
        public DbSet<Grupos> Grupos { get; set; }
        public DbSet<Asistencia> Asistencias { get; set; }
        public DbSet<Alumno> Alumnos { get; set; }

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            // Configurar la relación entre Asistencia y Alumno
            modelBuilder.Entity<Asistencia>()
                .HasOne(a => a.Alumno)
                .WithMany(a => a.Asistencias)
                .HasForeignKey(a => a.alumno_id)
                .OnDelete(DeleteBehavior.Restrict);

            // Configurar la relación entre Alumno y Grupo
            modelBuilder.Entity<Alumno>()
                .HasOne<Grupos>()
                .WithMany()
                .HasForeignKey(a => a.grupo_id)
                .OnDelete(DeleteBehavior.Restrict);

            // Configurar índice único para matrícula por grupo (opcional)
            modelBuilder.Entity<Alumno>()
                .HasIndex(a => new { a.matricula, a.grupo_id })
                .IsUnique()
                .HasFilter("matricula IS NOT NULL AND activo = 1");
        }
    }
}