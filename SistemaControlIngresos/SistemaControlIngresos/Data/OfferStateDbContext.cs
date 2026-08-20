using Microsoft.EntityFrameworkCore;
using MySqlConnector;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Data
{
    public class OfferStateDbContext : DbContext
    {
        public OfferStateDbContext(DbContextOptions<OfferStateDbContext> options) : base(options) { }

        public DbSet<OfferState> OfferState { get; set; }

        public async Task<List<OfferState>> GetAllOfferStatesAsync()
        {
            return await OfferState.FromSqlRaw("SELECT ID_OFFER_STATE as id_offer_state, NAME as name, STATUS as status FROM OFFER_STATES").ToListAsync();
        }

        public async Task<List<OfferState>> GetOfferStateByIdAsync(int id)
        {
            return await OfferState.FromSqlRaw("SELECT ID_OFFER_STATE as id_offer_state, NAME as name, STATUS as status FROM OFFER_STATES WHERE ID_OFFER_STATE = @Id", new MySqlParameter("@Id", id)).ToListAsync();
        }

        public async Task<bool> InsertOfferStateAsync(string name)
        {
            var rows = await Database.ExecuteSqlRawAsync("INSERT INTO OFFER_STATES (NAME) VALUES (@Name);", new MySqlParameter("@Name", name));
            return rows > 0;
        }

        public async Task<bool> UpdateOfferStateAsync(int id, string name)
        {
            var rows = await Database.ExecuteSqlRawAsync("UPDATE OFFER_STATES SET NAME = @Name WHERE ID_OFFER_STATE = @Id;", new MySqlParameter("@Id", id), new MySqlParameter("@Name", name));
            return rows > 0;
        }

        public async Task<bool> ToggleOfferStateStatusAsync(int id)
        {
            var rows = await Database.ExecuteSqlRawAsync("CALL ToggleOfferStateStatus(@Id);", new MySqlParameter("@Id", id));
            return rows > 0;
        }
    }
}
