using Microsoft.EntityFrameworkCore;
using MySqlConnector;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Data
{
    public class ContestServiceDbContext : DbContext
    {
        public ContestServiceDbContext(DbContextOptions<ContestServiceDbContext> options) : base(options) { }

        public DbSet<Service> Service { get; set; }

        public async Task<bool> InsertContestServiceAsync(int idContest, int idService)
        {
            var rows = await Database.ExecuteSqlRawAsync("CALL InsertContestService(@IdContest, @IdService);", new MySqlParameter("@IdContest", idContest), new MySqlParameter("@IdService", idService));
            return rows > 0;
        }

        public async Task<List<Service>> GetContestServicesAsync(int idContest)
        {
            return await Service.FromSqlRaw("CALL GetContestServices(@IdContest);", new MySqlParameter("@IdContest", idContest)).ToListAsync();
        }

        public async Task<List<Service>> GetServicesByContestIdAsync(int idContest)
        {
            return await Service.FromSqlRaw("CALL GetServicesByContestId(@IdContest);", new MySqlParameter("@IdContest", idContest)).ToListAsync();
        }

        public async Task<bool> DeleteContestServiceAsync(int idContest, int idService)
        {
            var rows = await Database.ExecuteSqlRawAsync("CALL DeleteContestService(@IdContest, @IdService);", new MySqlParameter("@IdContest", idContest), new MySqlParameter("@IdService", idService));
            return rows > 0;
        }
    }
}
