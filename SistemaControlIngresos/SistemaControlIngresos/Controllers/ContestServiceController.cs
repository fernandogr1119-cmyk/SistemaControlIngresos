using Microsoft.AspNetCore.Mvc;
using SistemaControlIngresos.Security;
using SistemaControlIngresos.Data;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [ModulePermission("concursos_publicos")]
    public class ContestServiceController : ControllerBase
    {
        private readonly ContestServiceDbContext _context;

        public ContestServiceController(ContestServiceDbContext context)
        {
            _context = context;
        }

        [HttpPost("InsertContestService")]
        public async Task<IActionResult> InsertContestService([FromBody] ContestServiceDto payload)
        {
            if (payload == null)
                return BadRequest("Payload invÃ¡lido.");

            int idContest = payload.id_contest;
            int idService = payload.id_service;
            var result = await _context.InsertContestServiceAsync(idContest, idService);
            return Ok(new { result = result });
        }

        [HttpGet("GetContestServices")]
        public async Task<IActionResult> GetContestServices(int idContest)
        {
            var list = await _context.GetContestServicesAsync(idContest);
            return Ok(list);
        }

        [HttpGet("GetServicesByContestId")]
        public async Task<IActionResult> GetServicesByContestId(int idContest)
        {
            var list = await _context.GetServicesByContestIdAsync(idContest);
            return Ok(list);
        }

        [HttpDelete("DeleteContestService")]
        public async Task<IActionResult> DeleteContestService(int idContest, int idService)
        {
            var result = await _context.DeleteContestServiceAsync(idContest, idService);
            return Ok(new { result = result });
        }
    }
}
