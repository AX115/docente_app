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
        }
    }

