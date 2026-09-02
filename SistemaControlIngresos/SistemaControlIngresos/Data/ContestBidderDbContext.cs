using Microsoft.EntityFrameworkCore;
using MySqlConnector;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Data
{
    public class ContestBidderDbContext : DbContext
    {
        public ContestBidderDbContext(DbContextOptions<ContestBidderDbContext> options) : base(options) { }

        public DbSet<ContestBidder> ContestBidder { get; set; }

        public async Task<List<ContestBidder>> GetContestBiddersAsync(int idContest)
        {
            return await ContestBidder.FromSqlRaw("CALL GetContestBidders(@IdContest);",
                new MySqlParameter("@IdContest", idContest)).ToListAsync();
        }

        public async Task<bool> InsertContestBidderAsync(int idContest, int idBidder, decimal bidMount)
        {
            var rows = await Database.ExecuteSqlRawAsync(
                "CALL InsertContestBidder(@IdContest, @IdBidder, @BidMount);",
                new MySqlParameter("@IdContest", idContest),
                new MySqlParameter("@IdBidder", idBidder),
                new MySqlParameter("@BidMount", bidMount));
            return rows > 0;
        }

        public async Task<bool> UpdateContestBidderAsync(int idContest, int idBidder, decimal bidMount)
        {
            var rows = await Database.ExecuteSqlRawAsync(
                "CALL UpdateContestBidder(@IdContest, @IdBidder, @BidMount);",
                new MySqlParameter("@IdContest", idContest),
                new MySqlParameter("@IdBidder", idBidder),
                new MySqlParameter("@BidMount", bidMount));
            return rows > 0;
        }

        public async Task<bool> DeleteContestBidderAsync(int idContest, int idBidder)
        {
            var rows = await Database.ExecuteSqlRawAsync(
                "CALL DeleteContestBidder(@IdContest, @IdBidder);",
                new MySqlParameter("@IdContest", idContest),
                new MySqlParameter("@IdBidder", idBidder));
            return rows > 0;
        }
    }
}
