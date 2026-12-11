using Microsoft.AspNetCore.Mvc;
using SistemaControlIngresos.Security;
using SistemaControlIngresos.Data;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [ModulePermission("socios")]
    public class SocioController : ControllerBase
    {
        private readonly SocioDbContext _context;

        public SocioController(SocioDbContext context)
        {
            _context = context;
        }

        [HttpGet("GetAllSocios")]
        public async Task<IActionResult> GetAllSocios()
        {
            var list = await _context.GetAllSociosAsync();
            return Ok(list);
        }

        [HttpGet("GetSocioById")]
        public async Task<IActionResult> GetSocioById(int id)
        {
            var list = await _context.GetSocioByIdAsync(id);
            if (list == null || list.Count == 0) return Ok("Socio no encontrado");
            return Ok(list[0]);
        }

        [HttpPost("InsertSocio")]
        public async Task<IActionResult> InsertSocio(Socio socio)
        {
            var result = await _context.InsertSocioAsync(socio.name);
            return Ok(new { result = result });
        }

        [HttpPut("UpdateSocio")]
        public async Task<IActionResult> UpdateSocio(Socio socio)
        {
            var result = await _context.UpdateSocioAsync(socio.id_socio, socio.name);
            return Ok(new { result = result });
        }

        [HttpPut("ToggleSocioStatus")]
        public async Task<IActionResult> ToggleSocioStatus(int id)
        {
            var result = await _context.ToggleSocioStatusAsync(id);
            return Ok(new { result = result });
        }
    }
}