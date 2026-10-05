using Microsoft.EntityFrameworkCore;
using MySqlConnector;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Data
{
    public class OfferDbContext : DbContext
    {
        public OfferDbContext(DbContextOptions<OfferDbContext> options) : base(options) { }

        public DbSet<Offer> Offer { get; set; }

        public async Task<List<Offer>> GetAllOffersAsync()
        {
            return await Offer.FromSqlRaw("CALL GetOffers()").ToListAsync();
        }

        public async Task<List<Offer>> GetOfferByIdAsync(int id)
        {
            return await Offer.FromSqlRaw("CALL GetOfferById(@Id)", new MySqlParameter("@Id", id)).ToListAsync();
        }

        public async Task<bool> InsertOfferAsync(int idClient, int idOfferType, int idOfferState, int? idSocio, string contactName, string contactPhone, string contactEmail, decimal honorarios, string period, string observations, DateTime? dateEntry)
        {
            var rows = await Database.ExecuteSqlRawAsync(
                "CALL InsertOffer(@IdClient, @IdOfferType, @IdOfferState, @IdSocio, @ContactName, @ContactPhone, @ContactEmail, @Honorarios, @Period, @Observations, @DateEntry);",
                new MySqlParameter("@IdClient", idClient),
                new MySqlParameter("@IdOfferType", idOfferType),
                new MySqlParameter("@IdOfferState", idOfferState),
                new MySqlParameter("@IdSocio", idSocio.HasValue ? (object)idSocio.Value : DBNull.Value),
                new MySqlParameter("@ContactName", contactName ?? string.Empty),
                new MySqlParameter("@ContactPhone", contactPhone ?? string.Empty),
                new MySqlParameter("@ContactEmail", contactEmail ?? string.Empty),
                new MySqlParameter("@Honorarios", honorarios),
                new MySqlParameter("@Period", period ?? string.Empty),
                new MySqlParameter("@Observations", observations ?? string.Empty),
                new MySqlParameter("@DateEntry", dateEntry.HasValue ? (object)dateEntry.Value : DBNull.Value)
            );

            return rows > 0;
        }

        public async Task<bool> UpdateOfferAsync(int idOffer, int idClient, int idOfferType, int idOfferState, int? idSocio, string contactName, string contactPhone, string contactEmail, decimal honorarios, string period, string observations, DateTime? dateEntry)
        {
            var rows = await Database.ExecuteSqlRawAsync(
                "CALL UpdateOffer(@IdOffer, @IdClient, @IdOfferType, @IdOfferState, @IdSocio, @ContactName, @ContactPhone, @ContactEmail, @Honorarios, @Period, @Observations, @DateEntry);",
                new MySqlParameter("@IdOffer", idOffer),
                new MySqlParameter("@IdClient", idClient),
                new MySqlParameter("@IdOfferType", idOfferType),
                new MySqlParameter("@IdOfferState", idOfferState),
                new MySqlParameter("@IdSocio", idSocio.HasValue ? (object)idSocio.Value : DBNull.Value),
                new MySqlParameter("@ContactName", contactName ?? string.Empty),
                new MySqlParameter("@ContactPhone", contactPhone ?? string.Empty),
                new MySqlParameter("@ContactEmail", contactEmail ?? string.Empty),
                new MySqlParameter("@Honorarios", honorarios),
                new MySqlParameter("@Period", period ?? string.Empty),
                new MySqlParameter("@Observations", observations ?? string.Empty),
                new MySqlParameter("@DateEntry", dateEntry.HasValue ? (object)dateEntry.Value : DBNull.Value)
            );

            return rows > 0;
        }

        public async Task<bool> DeleteOfferAsync(int idOffer)
        {
            var rows = await Database.ExecuteSqlRawAsync("CALL DeleteOffer(@IdOffer);", new MySqlParameter("@IdOffer", idOffer));
            return rows > 0;
        }
    }
}
