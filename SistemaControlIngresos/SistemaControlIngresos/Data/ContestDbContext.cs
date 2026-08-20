using Microsoft.EntityFrameworkCore;
using MySqlConnector;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Data
{
    public class ContestDbContext : DbContext
    {
        public ContestDbContext(DbContextOptions<ContestDbContext> options) : base(options) { }

        public DbSet<Contest> Contest { get; set; }

        public async Task<List<Contest>> GetAllContestsAsync()
        {
            return await Contest.FromSqlRaw("CALL GetContests()").ToListAsync();
        }

        public async Task<List<Contest>> GetContestByIdAsync(int id)
        {
            return await Contest.FromSqlRaw("CALL GetContestById(@Id)", new MySqlParameter("@Id", id)).ToListAsync();
        }

        public async Task<bool> InsertContestAsync(int idInstitution, int? contestYear, string procedureNumber, string contestType, string publication, decimal? budget, int? idWinner, DateTime? awardDate)
        {
            var rows = await Database.ExecuteSqlRawAsync(
                "CALL InsertContest(@IdInstitution, @ContestYear, @ProcedureNumber, @ContestType, @Publication, @Budget, @IdWinner, @AwardDate);",
                new MySqlParameter("@IdInstitution", idInstitution),
                new MySqlParameter("@ContestYear", contestYear.HasValue ? (object)contestYear.Value : DBNull.Value),
                new MySqlParameter("@ProcedureNumber", procedureNumber ?? string.Empty),
                new MySqlParameter("@ContestType", contestType ?? string.Empty),
                new MySqlParameter("@Publication", publication ?? string.Empty),
                new MySqlParameter("@Budget", budget.HasValue ? (object)budget.Value : DBNull.Value),
                new MySqlParameter("@IdWinner", idWinner.HasValue ? (object)idWinner.Value : DBNull.Value),
                new MySqlParameter("@AwardDate", awardDate.HasValue ? (object)awardDate.Value : DBNull.Value)
            );

            return rows > 0;
        }

        public async Task<bool> UpdateContestAsync(int idContest, int idInstitution, int? contestYear, string procedureNumber, string contestType, string publication, decimal? budget, int? idWinner, DateTime? awardDate)
        {
            var rows = await Database.ExecuteSqlRawAsync(
                "CALL UpdateContest(@IdContest, @IdInstitution, @ContestYear, @ProcedureNumber, @ContestType, @Publication, @Budget, @IdWinner, @AwardDate);",
                new MySqlParameter("@IdContest", idContest),
                new MySqlParameter("@IdInstitution", idInstitution),
                new MySqlParameter("@ContestYear", contestYear.HasValue ? (object)contestYear.Value : DBNull.Value),
                new MySqlParameter("@ProcedureNumber", procedureNumber ?? string.Empty),
                new MySqlParameter("@ContestType", contestType ?? string.Empty),
                new MySqlParameter("@Publication", publication ?? string.Empty),
                new MySqlParameter("@Budget", budget.HasValue ? (object)budget.Value : DBNull.Value),
                new MySqlParameter("@IdWinner", idWinner.HasValue ? (object)idWinner.Value : DBNull.Value),
                new MySqlParameter("@AwardDate", awardDate.HasValue ? (object)awardDate.Value : DBNull.Value)
            );

            return rows > 0;
        }

        public async Task<bool> DeleteContestAsync(int idContest)
        {
            var rows = await Database.ExecuteSqlRawAsync("CALL DeleteContest(@IdContest);", new MySqlParameter("@IdContest", idContest));
            return rows > 0;
        }
    }
}
