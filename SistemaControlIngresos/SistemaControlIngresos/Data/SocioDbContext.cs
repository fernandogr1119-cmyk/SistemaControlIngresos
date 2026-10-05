using Microsoft.EntityFrameworkCore;
using MySqlConnector;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Data
{
    public class SocioDbContext : DbContext
    {
        public SocioDbContext(DbContextOptions<SocioDbContext> options) : base(options) { }

        public DbSet<Socio> Socio { get; set; }

        public async Task<List<Socio>> GetAllSociosAsync()
        {
            return await Socio.FromSqlRaw("CALL GetSocios()").ToListAsync();
        }

        public async Task<List<Socio>> GetSocioByIdAsync(int id)
        {
            return await Socio.FromSqlRaw("CALL GetSocioById(@Id)", new MySqlParameter("@Id", id)).ToListAsync();
        }

        public async Task<bool> InsertSocioAsync(string name)
        {
            var rows = await Database.ExecuteSqlRawAsync("CALL InsertSocio(@Name);", new MySqlParameter("@Name", name));
            return rows > 0;
        }

        public async Task<bool> UpdateSocioAsync(int id, string name)
        {
            var rows = await Database.ExecuteSqlRawAsync("CALL UpdateSocio(@Id, @Name);", new MySqlParameter("@Id", id), new MySqlParameter("@Name", name));
            return rows > 0;
        }

        public async Task<bool> ToggleSocioStatusAsync(int id)
        {
            var rows = await Database.ExecuteSqlRawAsync("CALL ToggleSocioStatus(@Id);", new MySqlParameter("@Id", id));
            return rows > 0;
        }
    }
}