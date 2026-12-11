using Microsoft.AspNetCore.Mvc;
using SistemaControlIngresos.Security;
using SistemaControlIngresos.Data;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [ModulePermission("ofertas")]
    public class OfferServiceController : ControllerBase
    {
        private readonly OfferServiceDbContext _context;

        public OfferServiceController(OfferServiceDbContext context)
        {
            _context = context;
        }

        [HttpPost("InsertOfferService")]
        public async Task<IActionResult> InsertOfferService([FromBody] OfferServiceDto payload)
        {
            if (payload == null)
                return BadRequest("Payload invÃ¡lido.");

            int idOffer = payload.id_offer;
            int idService = payload.id_service;
            var result = await _context.InsertOfferServiceAsync(idOffer, idService);
            return Ok(new { result = result });
        }

        [HttpGet("GetOfferServices")]
        public async Task<IActionResult> GetOfferServices(int idOffer)
        {
            var list = await _context.GetOfferServicesAsync(idOffer);
            return Ok(list);
        }

        [HttpGet("GetServicesByOfferId")]
        public async Task<IActionResult> GetServicesByOfferId(int idOffer)
        {
            var list = await _context.GetServicesByOfferIdAsync(idOffer);
            return Ok(list);
        }

        [HttpDelete("DeleteOfferService")]
        public async Task<IActionResult> DeleteOfferService(int idOffer, int idService)
        {
            var result = await _context.DeleteOfferServiceAsync(idOffer, idService);
            return Ok(new { result = result });
        }
    }
}
