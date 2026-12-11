using Microsoft.AspNetCore.Mvc;
using SistemaControlIngresos.Security;
using SistemaControlIngresos.Data;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [ModulePermission("concursos_publicos")]
    public class ContestBidderController : ControllerBase
    {
        private readonly ContestBidderDbContext _context;

        public ContestBidderController(ContestBidderDbContext context)
        {
            _context = context;
        }

        [HttpGet("GetContestBidders")]
        public async Task<IActionResult> GetContestBidders(int idContest)
        {
            var list = await _context.GetContestBiddersAsync(idContest);
            return Ok(list);
        }

        [HttpPost("InsertContestBidder")]
        public async Task<IActionResult> InsertContestBidder([FromBody] ContestBidderDto payload)
        {
            if (payload == null)
                return BadRequest("Payload invÃ¡lido.");

            var result = await _context.InsertContestBidderAsync(payload.id_contest, payload.id_bidder, payload.bid_mount);
            return Ok(new { result = result });
        }

        [HttpPut("UpdateContestBidder")]
        public async Task<IActionResult> UpdateContestBidder([FromBody] ContestBidderDto payload)
        {
            if (payload == null)
                return BadRequest("Payload invÃ¡lido.");

            var result = await _context.UpdateContestBidderAsync(payload.id_contest, payload.id_bidder, payload.bid_mount);
            return Ok(new { result = result });
        }

        [HttpDelete("DeleteContestBidder")]
        public async Task<IActionResult> DeleteContestBidder(int idContest, int idBidder)
        {
            var result = await _context.DeleteContestBidderAsync(idContest, idBidder);
            return Ok(new { result = result });
        }
    }
}
