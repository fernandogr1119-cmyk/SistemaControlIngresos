using Microsoft.AspNetCore.Mvc;
using SistemaControlIngresos.Security;
using SistemaControlIngresos.Data;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [ModulePermission("ofertas")]
    public class OfferController : ControllerBase
    {
        private readonly OfferDbContext _context;

        public OfferController(OfferDbContext context)
        {
            _context = context;
        }

        [HttpGet("GetAllOffers")]
        public async Task<IActionResult> GetAllOffers()
        {
            var list = await _context.GetAllOffersAsync();
            return Ok(list);
        }

        [HttpGet("GetOfferById")]
        public async Task<IActionResult> GetOfferById(int id)
        {
            var list = await _context.GetOfferByIdAsync(id);
            if (list == null || list.Count == 0) return Ok("Oferta no encontrada");
            return Ok(list[0]);
        }

        [HttpPost("InsertOffer")]
        public async Task<IActionResult> InsertOffer([FromBody] OfferInsertDto dto)
        {
            if (dto == null)
                return BadRequest("Payload invÃ¡lido.");

            var result = await _context.InsertOfferAsync(
                dto.id_client,
                dto.id_offer_type,
                dto.id_offer_state,
                dto.id_socio,
                dto.contact_name,
                dto.contact_phone,
                dto.contact_email,
                dto.honorarios,
                dto.period,
                dto.observations,
                dto.date_entry
            );

            return Ok(new { result = result });
        }

        [HttpPut("UpdateOffer")]
        public async Task<IActionResult> UpdateOffer([FromBody] OfferUpdateDto dto)
        {
            if (dto == null)
                return BadRequest("Payload invÃ¡lido.");

            var result = await _context.UpdateOfferAsync(
                dto.id_offer,
                dto.id_client,
                dto.id_offer_type,
                dto.id_offer_state,
                dto.id_socio,
                dto.contact_name,
                dto.contact_phone,
                dto.contact_email,
                dto.honorarios,
                dto.period,
                dto.observations,
                dto.date_entry
            );

            return Ok(new { result = result });
        }

        [HttpDelete("DeleteOffer")]
        public async Task<IActionResult> DeleteOffer(int id)
        {
            var result = await _context.DeleteOfferAsync(id);
            return Ok(new { result = result });
        }
    }
}
