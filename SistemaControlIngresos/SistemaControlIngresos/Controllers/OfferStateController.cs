using Microsoft.AspNetCore.Mvc;
using SistemaControlIngresos.Security;
using SistemaControlIngresos.Data;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [ModulePermission("estados_oferta")]
    public class OfferStateController : ControllerBase
    {
        private readonly OfferStateDbContext _context;

        public OfferStateController(OfferStateDbContext context)
        {
            _context = context;
        }

        [HttpGet("GetAllOfferStates")]
        public async Task<IActionResult> GetAllOfferStates()
        {
            var list = await _context.GetAllOfferStatesAsync();
            return Ok(list);
        }

        [HttpGet("GetOfferStateById")]
        public async Task<IActionResult> GetOfferStateById(int id)
        {
            var list = await _context.GetOfferStateByIdAsync(id);
            if (list == null || list.Count == 0) return Ok("Estado de oferta no encontrado");
            return Ok(list[0]);
        }

        [HttpPost("InsertOfferState")]
        public async Task<IActionResult> InsertOfferState(OfferState offerState)
        {
            var result = await _context.InsertOfferStateAsync(offerState.name);
            return Ok(new { result = result });
        }

        [HttpPut("UpdateOfferState")]
        public async Task<IActionResult> UpdateOfferState(OfferState offerState)
        {
            var result = await _context.UpdateOfferStateAsync(offerState.id_offer_state, offerState.name);
            return Ok(new { result = result });
        }

        [HttpPut("ToggleOfferStateStatus")]
        public async Task<IActionResult> ToggleOfferStateStatus(int id)
        {
            var result = await _context.ToggleOfferStateStatusAsync(id);
            return Ok(new { result = result });
        }
    }
}
