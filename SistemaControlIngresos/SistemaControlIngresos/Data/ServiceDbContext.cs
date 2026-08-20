using Microsoft.EntityFrameworkCore;
using MySqlConnector;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Data
{
    public class ServiceDbContext : DbContext
    {
        public ServiceDbContext(DbContextOptions<ServiceDbContext> options) : base(options) { }

        public DbSet<Service> Service { get; set; }

        public async Task<List<Service>> GetAllServicesAsync()
        {
            return await Service.FromSqlRaw("CALL GetServices()").ToListAsync();
        }

        public async Task<List<Service>> GetServiceByIdAsync(int id)
        {
            return await Service.FromSqlRaw("CALL GetServiceById(@Id)", new MySqlParameter("@Id", id)).ToListAsync();
        }

        public async Task<bool> InsertServiceAsync(string name)
        {
            var rows = await Database.ExecuteSqlRawAsync("CALL InsertService(@Name);", new MySqlParameter("@Name", name));
            return rows > 0;
        }

        public async Task<bool> UpdateServiceAsync(int id, string name)
        {
            var rows = await Database.ExecuteSqlRawAsync("CALL UpdateService(@Id, @Name);", new MySqlParameter("@Id", id), new MySqlParameter("@Name", name));
            return rows > 0;
        }

        public async Task<bool> ToggleServiceStatusAsync(int id)
        {
            var rows = await Database.ExecuteSqlRawAsync("CALL ToggleServiceStatus(@Id);", new MySqlParameter("@Id", id));
            return rows > 0;
        }
    }
}
