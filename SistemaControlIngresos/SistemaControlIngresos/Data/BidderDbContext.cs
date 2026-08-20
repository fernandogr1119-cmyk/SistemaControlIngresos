using Microsoft.EntityFrameworkCore;
using MySqlConnector;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Data
{
    public class BidderDbContext : DbContext
    {
        public BidderDbContext(DbContextOptions<BidderDbContext> options) : base(options) { }

        public DbSet<Bidder> Bidder { get; set; }

        public async Task<List<Bidder>> GetAllBiddersAsync()
        {
            return await Bidder.FromSqlRaw("CALL GetBidders()").ToListAsync();
        }

        public async Task<List<Bidder>> GetBidderByIdAsync(int id)
        {
            return await Bidder.FromSqlRaw("CALL GetBidderById(@Id)", new MySqlParameter("@Id", id)).ToListAsync();
        }

        public async Task<bool> InsertBidderAsync(string name)
        {
            var rows = await Database.ExecuteSqlRawAsync("CALL InsertBidder(@Name);", new MySqlParameter("@Name", name));
            return rows > 0;
        }

        public async Task<bool> UpdateBidderAsync(int id, string name)
        {
            var rows = await Database.ExecuteSqlRawAsync("CALL UpdateBidder(@Id, @Name);", new MySqlParameter("@Id", id), new MySqlParameter("@Name", name));
            return rows > 0;
        }

        public async Task<bool> ToggleBidderStatusAsync(int id)
        {
            var rows = await Database.ExecuteSqlRawAsync("CALL ToggleBidderStatus(@Id);", new MySqlParameter("@Id", id));
            return rows > 0;
        }
    }
}
