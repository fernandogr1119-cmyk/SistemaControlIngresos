using Microsoft.EntityFrameworkCore;
using MySqlConnector;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Data
{
    public class OfferTypeDbContext : DbContext
    {
        public OfferTypeDbContext(DbContextOptions<OfferTypeDbContext> options) : base(options) { }

        public DbSet<OfferType> OfferType { get; set; }

        public async Task<List<OfferType>> GetAllOfferTypesAsync()
        {
            return await OfferType.FromSqlRaw("SELECT ID_OFFER_TYPE as id_offer_type, NAME as name, STATUS as status FROM OFFER_TYPES").ToListAsync();
        }

        public async Task<List<OfferType>> GetOfferTypeByIdAsync(int id)
        {
            return await OfferType.FromSqlRaw("SELECT ID_OFFER_TYPE as id_offer_type, NAME as name, STATUS as status FROM OFFER_TYPES WHERE ID_OFFER_TYPE = @Id", new MySqlParameter("@Id", id)).ToListAsync();
        }

        public async Task<bool> InsertOfferTypeAsync(string name)
        {
            var rows = await Database.ExecuteSqlRawAsync("INSERT INTO OFFER_TYPES (NAME) VALUES (@Name);", new MySqlParameter("@Name", name));
            return rows > 0;
        }

        public async Task<bool> UpdateOfferTypeAsync(int id, string name)
        {
            var rows = await Database.ExecuteSqlRawAsync("UPDATE OFFER_TYPES SET NAME = @Name WHERE ID_OFFER_TYPE = @Id;", new MySqlParameter("@Id", id), new MySqlParameter("@Name", name));
            return rows > 0;
        }

        public async Task<bool> ToggleOfferTypeStatusAsync(int id)
        {
            var rows = await Database.ExecuteSqlRawAsync("CALL ToggleOfferTypeStatus(@Id);", new MySqlParameter("@Id", id));
            return rows > 0;
        }
    }
}
