Entidades_Categoria
using System;
using System.Collections.Generic;
using System.Text;

namespace Restaurante.Datos.Entidades {
    public class Categorias
    {
        public int id { get; set; }
        public string detalle { get; set; }
    }
}
Entidades_Producto

using System;
using System.Collections.Generic;
using System.Text;
using System.ComponentModel.DataAnnotations;
namespace Restaurante.Datos.Entidades {
    public class Producto 
    {
        public int Id { get; set; }
        [Required]
        [MaxLength(150)]
        public string Nombre { get; set; }
        [Required]
        public decimal PVP { get; set; }
        [Required]
        public decimal Costo_Fabricacion { get; set; }

        //la tabla de productos

        public int CategoriasId { get; set; }
        public Categorias Categorias { get; set; }
    }
}
Entidades_Rol

using System;
namespace Restaurante.Datos.Entidades {
    public class Rol 
    {
        public int Id { get; set; }
        public string Nombre { get; set; } = string.Empty;
    }
}
Entidades_Usuario   
namespace Restaurante.Datos.Entidades {
    public class Usuario
    {
        public int Id { get; set; }
        public string Nombre { get; set; } = string.Empty;
        public string NombreUsuario { get; set; } = string.Empty;
        public int RolId { get; set; }
        public Rol Rol { get; set; } = null!;
    }
}
Entidades_RestauranteDbContext
sing System;
using System.Collections.Generic;
using System.Text;
using Microsoft.EntityFrameworkCore;
using Restaurante.Datos.Entidades;
namespace Restaurante.Datos {
    public class RestauranteDbContext:DbContext
    {

        public DbSet<Producto> Productos { get; set; }
        public DbSet<Categorias> Categorias { get; set; }
        public DbSet<Rol> Roles { get; set; }
        public DbSet<Usuario> Usuarios { get; set; }
        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            modelBuilder.Entity<Usuario>()
                .HasOne(u => u.Rol)
                .WithMany()
                .HasForeignKey(u => u.RolId)
                .OnDelete(DeleteBehavior.Restrict);
        }
        protected override void OnConfiguring(DbContextOptionsBuilder optionsBuilder)
        {
            optionsBuilder.UseSqlServer(
     @"Server=.\SQLEXPRESS;Database=RestauranteSemana5;Trusted_Connection=True;TrustServerCertificate=True;");
        }
    }
}