using Microsoft.AspNetCore.Mvc;
using SistemaControlIngresos.Security;
using SistemaControlIngresos.Data;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [ModulePermission("tipos_oferta")]
    public class OfferTypeController : ControllerBase
    {
        private readonly OfferTypeDbContext _context;

        public OfferTypeController(OfferTypeDbContext context)
        {
            _context = context;
        }

        [HttpGet("GetAllOfferTypes")]
        public async Task<IActionResult> GetAllOfferTypes()
        {
            var list = await _context.GetAllOfferTypesAsync();
            return Ok(list);
        }

        [HttpGet("GetOfferTypeById")]
        public async Task<IActionResult> GetOfferTypeById(int id)
        {
            var list = await _context.GetOfferTypeByIdAsync(id);
            if (list == null || list.Count == 0) return Ok("Tipo de oferta no encontrado");
            return Ok(list[0]);
        }

        [HttpPost("InsertOfferType")]
        public async Task<IActionResult> InsertOfferType(OfferType offerType)
        {
            var result = await _context.InsertOfferTypeAsync(offerType.name);
            return Ok(new { result = result });
        }

        [HttpPut("UpdateOfferType")]
        public async Task<IActionResult> UpdateOfferType(OfferType offerType)
        {
            var result = await _context.UpdateOfferTypeAsync(offerType.id_offer_type, offerType.name);
            return Ok(new { result = result });
        }

        [HttpPut("ToggleOfferTypeStatus")]
        public async Task<IActionResult> ToggleOfferTypeStatus(int id)
        {
            var result = await _context.ToggleOfferTypeStatusAsync(id);
            return Ok(new { result = result });
        }
    }
}
