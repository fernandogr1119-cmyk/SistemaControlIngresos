using Microsoft.EntityFrameworkCore;
using MySqlConnector;
using SistemaControlIngresos.Models;
using System.Xml.Linq;
using SistemaControlIngresos.Models.Model_Reports;

namespace SistemaControlIngresos.Data.Db_Context_Reports
{
    public class ReportsDbContext : DbContext
    {
        public ReportsDbContext(DbContextOptions<ReportsDbContext> options) : base(options)
        {
        }

        public DbSet<ProjectReportByMonth> ProjectReportByMonth { get; set; }
        public DbSet<ProjectReportByStatus> ProjectReportByStatus { get; set; }
        public DbSet<TotalEarningsMinusAmount> TotalEarningsMinusAmount { get; set; }
        public DbSet<ReportControlClients> ReportControlClients { get; set; }
        public DbSet<EarningsInColones> EarningsInColones { get; set; }
        public DbSet<EarningsInDollars> EarningsInDollars { get; set; }
        public DbSet<ConsolidatedEarningsInColones> ConsolidatedEarningsInColones { get; set; }
        public DbSet<ReportByTypeWorkAndClient> ReportByTypeWorkAndClient { get; set; }
        public DbSet<ReportByTypeSector> ReportByTypeSector { get; set; }
        public DbSet<ReportIncomeDistribution> ReportIncomeDistribution { get; set; }
        public DbSet<OffersByService> OffersByService { get; set; }
        public DbSet<ContestsByService> ContestsByService { get; set; }
        public DbSet<ServicesNotContracted> ServicesNotContracted { get; set; }
        public DbSet<OffersByMountRange> OffersByMountRange { get; set; }
        public DbSet<OffersContestParticipation> OffersContestParticipation { get; set; }
        public DbSet<BiddersByContest> BiddersByContest { get; set; }
        public DbSet<ClientHistory> ClientHistory { get; set; }
        public DbSet<MonthlyStats> MonthlyStats { get; set; }
        public DbSet<MonthlyDetail> MonthlyDetail { get; set; }
        public DbSet<OffersByState> OffersByState { get; set; }
        public DbSet<ContestsByState> ContestsByState { get; set; }
        public DbSet<ContestMonthlyStats> ContestMonthlyStats { get; set; }
        public DbSet<ContestMonthlyDetail> ContestMonthlyDetail { get; set; }
        public DbSet<OfferStatsBySector> OfferStatsBySector { get; set; }
        public DbSet<ContestStatsBySector> ContestStatsBySector { get; set; }

        // Método OnModelCreating para configurar la entidad sin clave
        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            modelBuilder.Entity<ReportControlClients>().HasNoKey();
            modelBuilder.Entity<TotalEarningsMinusAmount>().HasNoKey();
            modelBuilder.Entity<EarningsInColones>().HasNoKey();
            modelBuilder.Entity<EarningsInDollars>().HasNoKey();
            modelBuilder.Entity<ConsolidatedEarningsInColones>().HasNoKey();
            modelBuilder.Entity<OffersByService>().HasNoKey();
            modelBuilder.Entity<ContestsByService>().HasNoKey();
            modelBuilder.Entity<ServicesNotContracted>().HasNoKey();
            modelBuilder.Entity<OffersByMountRange>().HasNoKey();
            modelBuilder.Entity<OffersContestParticipation>().HasNoKey();
            modelBuilder.Entity<BiddersByContest>().HasNoKey();
            modelBuilder.Entity<ClientHistory>().HasNoKey();
            modelBuilder.Entity<MonthlyStats>().HasNoKey();
            modelBuilder.Entity<MonthlyDetail>().HasNoKey();
            modelBuilder.Entity<OffersByState>().HasNoKey();
            modelBuilder.Entity<ContestsByState>().HasNoKey();
            modelBuilder.Entity<ContestMonthlyStats>().HasNoKey();
            modelBuilder.Entity<ContestMonthlyDetail>().HasNoKey();
            modelBuilder.Entity<OfferStatsBySector>().HasNoKey();
            modelBuilder.Entity<ContestStatsBySector>().HasNoKey();
            base.OnModelCreating(modelBuilder);
        }

        public async Task<List<ProjectReportByMonth>> ReportGetProjectReportByMonth(DateTime p_start_date, DateTime p_end_date)
        {
            return await ProjectReportByMonth.FromSqlRaw("CALL ReportGetProjectReportByMonth(@p_start_date, @p_end_date)", 
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }
        public async Task<List<ProjectReportByStatus>> ReportGetProjectReportByStatus(bool p_is_facturado, int p_year)
        {   
            return await ProjectReportByStatus.FromSqlRaw("CALL ReportGetProjectReportByStatus(@p_is_facturado, @p_year)",
                new MySqlParameter("@p_is_facturado", p_is_facturado),
                new MySqlParameter("@p_year", p_year)).ToListAsync();
        }
        public async Task<List<TotalEarningsMinusAmount>> ReportGetTotalEarningsMinusAmount(int p_year, int p_client_id, DateTime p_start_date, DateTime p_end_date)
        {
            return await TotalEarningsMinusAmount.FromSqlRaw("CALL ReportGetTotalEarningsMinusAmount(@p_year, @p_client_id , @p_start_date , @p_end_date)",
                new MySqlParameter("@p_year", p_year),
                new MySqlParameter("@p_client_id", p_client_id),
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }
        public async Task<List<EarningsInColones>> ReportGetEarningsInColones(DateTime p_start_date, DateTime p_end_date)
        {
            return await EarningsInColones.FromSqlRaw("CALL ReportGetEarningsInColones(@p_start_date, @p_end_date)",
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }
        public async Task<List<EarningsInDollars>> ReportGetEarningsInDollars(DateTime p_start_date, DateTime p_end_date)
        {
            return await EarningsInDollars.FromSqlRaw("CALL ReportGetEarningsInDollars(@p_start_date, @p_end_date)",
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }
        public async Task<List<ConsolidatedEarningsInColones>> ReportGetConsolidatedEarningsInColones(DateTime p_start_date, DateTime p_end_date)
        {
            return await ConsolidatedEarningsInColones.FromSqlRaw("CALL ReportGetConsolidatedEarningsInColones(@p_start_date, @p_end_date)",
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }

        public async Task<List<ReportByTypeWorkAndClient>> ReportGetProjectReportByTypeWorkAndClient(int p_type_work_id, int p_client_id, DateTime p_start_date, DateTime p_end_date)
        {
            return await ReportByTypeWorkAndClient.FromSqlRaw("CALL ReportGetProjectReportByTypeWorkAndClient(@p_type_work_id, @p_client_id, @p_start_date, @p_end_date)",
                new MySqlParameter("@p_type_work_id", p_type_work_id),
                new MySqlParameter("@p_client_id", p_client_id),
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }

        public async Task<List<ReportControlClients>> ReportGetControlClients(int p_year, DateTime p_start_date, DateTime p_end_date)
        {
            return await ReportControlClients.FromSqlRaw("CALL ReportGetControlClients(@p_year, @p_start_date, @p_end_date)",
                new MySqlParameter("@p_year", p_year),
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }

        public async Task<List<ReportByTypeSector>> ReportGetProjectReportByTypeSector(string p_type_sector, DateTime p_start_date, DateTime p_end_date)
        {
            return await ReportByTypeSector.FromSqlRaw("CALL ReportGetProjectReportByTypeSector(@p_type_sector, @p_start_date, @p_end_date)",
                new MySqlParameter("@p_type_sector", p_type_sector),
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }

        public async Task<List<ReportIncomeDistribution>> GetAllIncomesReport(DateTime p_start_date, DateTime p_end_date)
        {
            return await ReportIncomeDistribution.FromSqlRaw("CALL GetAllIncomesReport(@p_start_date, @p_end_date)",
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }

        public async Task<List<OffersByService>> ReportGetOffersByService(int? p_id_service, DateTime p_start_date, DateTime p_end_date)
        {
            return await OffersByService.FromSqlRaw("CALL ReportGetOffersByService(@p_id_service, @p_start_date, @p_end_date)",
                new MySqlParameter("@p_id_service", p_id_service ?? (object)DBNull.Value),
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }

        public async Task<List<ContestsByService>> ReportGetContestsByService(int p_id_service, DateTime p_start_date, DateTime p_end_date)
        {
            return await ContestsByService.FromSqlRaw("CALL ReportGetContestsByService(@p_id_service, @p_start_date, @p_end_date)",
                new MySqlParameter("@p_id_service", p_id_service),
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }

        public async Task<List<ServicesNotContracted>> ReportGetServicesNotContracted(DateTime p_start_date, DateTime p_end_date, string p_origen)
        {
            return await ServicesNotContracted.FromSqlRaw("CALL ReportGetServicesNotContracted(@p_start_date, @p_end_date, @p_origen)",
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date),
                new MySqlParameter("@p_origen", p_origen)).ToListAsync();
        }

        public async Task<List<OffersByMountRange>> ReportGetOffersByMountRange(decimal p_min_mount, decimal p_max_mount, DateTime p_start_date, DateTime p_end_date)
        {
            return await OffersByMountRange.FromSqlRaw("CALL ReportGetOffersByMountRange(@p_min_mount, @p_max_mount, @p_start_date, @p_end_date)",
                new MySqlParameter("@p_min_mount", p_min_mount),
                new MySqlParameter("@p_max_mount", p_max_mount),
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }

        public async Task<List<OffersContestParticipation>> ReportGetOffersContestParticipation(int p_id_bidder, DateTime p_start_date, DateTime p_end_date)
        {
            return await OffersContestParticipation.FromSqlRaw("CALL ReportGetOffersContestParticipation(@p_id_bidder, @p_start_date, @p_end_date)",
                new MySqlParameter("@p_id_bidder", p_id_bidder),
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }

        public async Task<List<BiddersByContest>> ReportGetBiddersByContest(decimal p_min_mount, decimal p_max_mount, DateTime p_start_date, DateTime p_end_date)
        {
            return await BiddersByContest.FromSqlRaw("CALL ReportGetBiddersByContest(@p_min_mount, @p_max_mount, @p_start_date, @p_end_date)",
                new MySqlParameter("@p_min_mount", p_min_mount),
                new MySqlParameter("@p_max_mount", p_max_mount),
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }

        public async Task<List<ClientHistory>> ReportGetClientHistory(int p_ID_CLIENT, DateTime p_start_date, DateTime p_end_date)
        {
            return await ClientHistory.FromSqlRaw("CALL ReportGetClientHistory(@p_ID_CLIENT, @p_start_date, @p_end_date)",
                new MySqlParameter("@p_ID_CLIENT", p_ID_CLIENT),
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }

        public async Task<List<MonthlyStats>> ReportMonthlyStats(DateTime p_start_date, DateTime p_end_date)
        {
            return await MonthlyStats.FromSqlRaw("CALL ReportMonthlyStats(@p_start_date, @p_end_date)",
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }

        public async Task<List<MonthlyDetail>> ReportMonthlyDetail(DateTime p_start_date, DateTime p_end_date)
        {
            return await MonthlyDetail.FromSqlRaw("CALL ReportMonthlyDetail(@p_start_date, @p_end_date)",
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }

        public async Task<List<OffersByState>> ReportGetOffersByState(string p_estado, DateTime p_start_date, DateTime p_end_date)
        {
            return await OffersByState.FromSqlRaw("CALL ReportGetOffersByState(@p_estado, @p_start_date, @p_end_date)",
                new MySqlParameter("@p_estado", p_estado),
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }

        public async Task<List<ContestsByState>> ReportGetContestsByState(string p_estado, DateTime p_start_date, DateTime p_end_date)
        {
            return await ContestsByState.FromSqlRaw("CALL ReportGetContestsByState(@p_estado, @p_start_date, @p_end_date)",
                new MySqlParameter("@p_estado", p_estado),
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }

        public async Task<List<ContestMonthlyStats>> ReportContestMonthlyStats(DateTime p_start_date, DateTime p_end_date)
        {
            return await ContestMonthlyStats.FromSqlRaw("CALL ReportContestMonthlyStats(@p_start_date, @p_end_date)",
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }

        public async Task<List<ContestMonthlyDetail>> ReportContestMonthlyDetail(DateTime p_start_date, DateTime p_end_date)
        {
            return await ContestMonthlyDetail.FromSqlRaw("CALL ReportContestMonthlyDetail(@p_start_date, @p_end_date)",
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }

        public async Task<List<OfferStatsBySector>> ReportOfferStatsBySector(DateTime p_start_date, DateTime p_end_date)
        {
            return await OfferStatsBySector.FromSqlRaw("CALL ReportOfferStatsBySector(@p_start_date, @p_end_date)",
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }

        public async Task<List<ContestStatsBySector>> ReportContestStatsBySector(DateTime p_start_date, DateTime p_end_date)
        {
            return await ContestStatsBySector.FromSqlRaw("CALL ReportContestStatsBySector(@p_start_date, @p_end_date)",
                new MySqlParameter("@p_start_date", p_start_date),
                new MySqlParameter("@p_end_date", p_end_date)).ToListAsync();
        }
    }
}
