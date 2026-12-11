using Microsoft.AspNetCore.Mvc;
using SistemaControlIngresos.Security;
using SistemaControlIngresos.Data;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [ModulePermission("competidores")]
    public class BidderController : ControllerBase
    {
        private readonly BidderDbContext _context;

        public BidderController(BidderDbContext context)
        {
            _context = context;
        }

        [HttpGet("GetAllBidders")]
        public async Task<IActionResult> GetAllBidders()
        {
            var list = await _context.GetAllBiddersAsync();
            return Ok(list);
        }

        [HttpGet("GetBidderById")]
        public async Task<IActionResult> GetBidderById(int id)
        {
            var list = await _context.GetBidderByIdAsync(id);
            if (list == null || list.Count == 0) return Ok("Oferente no encontrado");
            return Ok(list[0]);
        }

        [HttpPost("InsertBidder")]
        public async Task<IActionResult> InsertBidder(Bidder bidder)
        {
            var result = await _context.InsertBidderAsync(bidder.name);
            return Ok(new { result = result });
        }

        [HttpPut("UpdateBidder")]
        public async Task<IActionResult> UpdateBidder(Bidder bidder)
        {
            var result = await _context.UpdateBidderAsync(bidder.id_bidder, bidder.name);
            return Ok(new { result = result });
        }

        [HttpPut("ToggleBidderStatus")]
        public async Task<IActionResult> ToggleBidderStatus(int id)
        {
            var result = await _context.ToggleBidderStatusAsync(id);
            return Ok(new { result = result });
        }
    }
}
