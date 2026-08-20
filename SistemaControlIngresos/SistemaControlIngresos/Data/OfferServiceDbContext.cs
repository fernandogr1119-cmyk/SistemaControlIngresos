using Microsoft.EntityFrameworkCore;
using MySqlConnector;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Data
{
    public class OfferServiceDbContext : DbContext
    {
        public OfferServiceDbContext(DbContextOptions<OfferServiceDbContext> options) : base(options) { }

        public DbSet<Service> Service { get; set; }

        public async Task<bool> InsertOfferServiceAsync(int idOffer, int idService)
        {
            var rows = await Database.ExecuteSqlRawAsync("CALL InsertOfferService(@IdOffer, @IdService);", new MySqlParameter("@IdOffer", idOffer), new MySqlParameter("@IdService", idService));
            return rows > 0;
        }

        public async Task<List<Service>> GetOfferServicesAsync(int idOffer)
        {
            return await Service.FromSqlRaw("CALL GetOfferServices(@IdOffer);", new MySqlParameter("@IdOffer", idOffer)).ToListAsync();
        }

        public async Task<List<Service>> GetServicesByOfferIdAsync(int idOffer)
        {
            return await Service.FromSqlRaw("CALL GetServicesByOfferId(@IdOffer);", new MySqlParameter("@IdOffer", idOffer)).ToListAsync();
        }

        public async Task<bool> DeleteOfferServiceAsync(int idOffer, int idService)
        {
            var rows = await Database.ExecuteSqlRawAsync("CALL DeleteOfferService(@IdOffer, @IdService);", new MySqlParameter("@IdOffer", idOffer), new MySqlParameter("@IdService", idService));
            return rows > 0;
        }
    }
}
