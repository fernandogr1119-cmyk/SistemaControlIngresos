using Microsoft.AspNetCore.Mvc;
using SistemaControlIngresos.Security;
using Microsoft.EntityFrameworkCore;
using SistemaControlIngresos.Data;
using SistemaControlIngresos.Data.Db_Context_Reports;
using SistemaControlIngresos.Models;
using SistemaControlIngresos.Models.Model_Reports;

namespace SistemaControlIngresos.Controllers.Controller_Report
{
    [Route("api/[controller]")]
    [ApiController]
    [ModulePermission("dashboard", "distribucion_ingresos", "reportes_ofertas")]
    public class ReportsController : ControllerBase
    {
        private readonly ReportsDbContext _context;

        public ReportsController(ReportsDbContext context)
        {
            _context = context;
        }

        [HttpGet("ReportGetProjectReportByMonth")]
        public async Task<ActionResult<ProjectReportByMonth>> ReportGetProjectReportByMonth(DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportGetProjectReportByMonth(p_start_date, p_end_date);
            return Ok(reports);
        }

        [HttpGet("ReportGetProjectReportByStatus")]
        public async Task<ActionResult<ProjectReportByStatus>> ReportGetProjectReportByStatus(bool p_is_facturado, int p_year)
        {
            var reports = await _context.ReportGetProjectReportByStatus(p_is_facturado,p_year);
            return Ok(reports);
        }

        [HttpGet("ReportGetTotalEarningsMinusAmount")]
        public async Task<ActionResult<TotalEarningsMinusAmount>> ReportGetTotalEarningsMinusAmount(int p_year, int p_client_id, DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportGetTotalEarningsMinusAmount(p_year, p_client_id, p_start_date, p_end_date);
            return Ok(reports);
        }

        [HttpGet("ReportGetEarningsInColones")]
        public async Task<ActionResult<EarningsInColones>> ReportGetEarningsInColones(DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportGetEarningsInColones(p_start_date, p_end_date);
            return Ok(reports);
        }

        [HttpGet("ReportGetEarningsInDollars")]
        public async Task<ActionResult<EarningsInDollars>> ReportGetEarningsInDollars(DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportGetEarningsInDollars(p_start_date, p_end_date);
            return Ok(reports);
        }

        [HttpGet("ReportGetConsolidatedEarningsInColones")]
        public async Task<ActionResult<ConsolidatedEarningsInColones>> ReportGetConsolidatedEarningsInColones(DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportGetConsolidatedEarningsInColones(p_start_date, p_end_date);
            return Ok(reports);
        }

        [HttpGet("ReportGetProjectReportByTypeWorkAndClient")]
        public async Task<ActionResult<ConsolidatedEarningsInColones>> ReportGetProjectReportByTypeWorkAndClient(int p_type_work_id, int p_client_id, DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportGetProjectReportByTypeWorkAndClient(p_type_work_id, p_client_id, p_start_date, p_end_date);
            return Ok(reports);
        }

        [HttpGet("ReportControlClients")]
        public async Task<ActionResult<ReportControlClients>> ReportControlClients(int p_year, DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportGetControlClients(p_year, p_start_date, p_end_date);
            return Ok(reports);
        }

        [HttpGet("ReportGetProjectReportByTypeSector")]
        public async Task<ActionResult<ReportByTypeSector>> ReportGetProjectReportByTypeSector(string p_type_sector, DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportGetProjectReportByTypeSector(p_type_sector, p_start_date, p_end_date);
            return Ok(reports);
        }

        [HttpGet("GetAllIncomesReport")]
        public async Task<ActionResult<List<ReportIncomeDistribution>>> GetAllIncomesReport(DateTime p_start_date, DateTime p_end_date)
        {
            var report = await _context.GetAllIncomesReport(p_start_date, p_end_date);
            return Ok(report);
        }

        [HttpGet("ReportGetOffersByService")]
        public async Task<ActionResult<List<OffersByService>>> ReportGetOffersByService(int? p_id_service, DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportGetOffersByService(p_id_service, p_start_date, p_end_date);
            return Ok(reports);
        }

        [HttpGet("ReportGetContestsByService")]
        public async Task<ActionResult<List<ContestsByService>>> ReportGetContestsByService(int p_id_service, DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportGetContestsByService(p_id_service, p_start_date, p_end_date);
            return Ok(reports);
        }

        [HttpGet("ReportGetServicesNotContracted")]
        public async Task<ActionResult<List<ServicesNotContracted>>> ReportGetServicesNotContracted(DateTime p_start_date, DateTime p_end_date, string p_origen)
        {
            var reports = await _context.ReportGetServicesNotContracted(p_start_date, p_end_date, p_origen);
            return Ok(reports);
        }

        [HttpGet("ReportGetOffersByMountRange")]
        public async Task<ActionResult<List<OffersByMountRange>>> ReportGetOffersByMountRange(decimal p_min_mount, decimal p_max_mount, DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportGetOffersByMountRange(p_min_mount, p_max_mount, p_start_date, p_end_date);
            return Ok(reports);
        }

        [HttpGet("ReportGetOffersContestParticipation")]
        public async Task<ActionResult<List<OffersContestParticipation>>> ReportGetOffersContestParticipation(int p_id_bidder, DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportGetOffersContestParticipation(p_id_bidder, p_start_date, p_end_date);
            return Ok(reports);
        }

        [HttpGet("ReportGetBiddersByContest")]
        public async Task<ActionResult<List<BiddersByContest>>> ReportGetBiddersByContest(decimal p_min_mount, decimal p_max_mount, DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportGetBiddersByContest(p_min_mount, p_max_mount, p_start_date, p_end_date);
            return Ok(reports);
        }

        [HttpGet("ReportGetClientHistory")]
        public async Task<ActionResult<List<ClientHistory>>> ReportGetClientHistory(int p_ID_CLIENT, DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportGetClientHistory(p_ID_CLIENT, p_start_date, p_end_date);
            return Ok(reports);
        }

        [HttpGet("ReportMonthlyStats")]
        public async Task<ActionResult<List<MonthlyStats>>> ReportMonthlyStats(int p_year)
        {
            var reports = await _context.ReportMonthlyStats(p_year);
            return Ok(reports);
        }

        [HttpGet("ReportMonthlyDetail")]
        public async Task<ActionResult<List<MonthlyDetail>>> ReportMonthlyDetail(DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportMonthlyDetail(p_start_date, p_end_date);
            return Ok(reports);
        }

        [HttpGet("ReportGetOffersByState")]
        public async Task<ActionResult<List<OffersByState>>> ReportGetOffersByState(string p_estado, DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportGetOffersByState(p_estado, p_start_date, p_end_date);
            return Ok(reports);
        }

        [HttpGet("ReportGetContestsByState")]
        public async Task<ActionResult<List<ContestsByState>>> ReportGetContestsByState(string p_estado, DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportGetContestsByState(p_estado, p_start_date, p_end_date);
            return Ok(reports);
        }

        [HttpGet("ReportContestMonthlyStats")]
        public async Task<ActionResult<List<ContestMonthlyStats>>> ReportContestMonthlyStats(int p_year)
        {
            var reports = await _context.ReportContestMonthlyStats(p_year);
            return Ok(reports);
        }

        [HttpGet("ReportContestMonthlyDetail")]
        public async Task<ActionResult<List<ContestMonthlyDetail>>> ReportContestMonthlyDetail(DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportContestMonthlyDetail(p_start_date, p_end_date);
            return Ok(reports);
        }

        [HttpGet("ReportOfferStatsBySector")]
        public async Task<ActionResult<List<OfferStatsBySector>>> ReportOfferStatsBySector(DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportOfferStatsBySector(p_start_date, p_end_date);
            return Ok(reports);
        }

        [HttpGet("ReportContestStatsBySector")]
        public async Task<ActionResult<List<ContestStatsBySector>>> ReportContestStatsBySector(DateTime p_start_date, DateTime p_end_date)
        {
            var reports = await _context.ReportContestStatsBySector(p_start_date, p_end_date);
            return Ok(reports);
        }
    }
}
