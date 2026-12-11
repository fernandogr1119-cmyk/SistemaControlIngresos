using Microsoft.AspNetCore.Mvc;
using SistemaControlIngresos.Security;
using SistemaControlIngresos.Data;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [ModulePermission("servicios")]
    public class ServiceController : ControllerBase
    {
        private readonly ServiceDbContext _context;

        public ServiceController(ServiceDbContext context)
        {
            _context = context;
        }

        [HttpGet("GetAllServices")]
        public async Task<IActionResult> GetAllServices()
        {
            var list = await _context.GetAllServicesAsync();
            return Ok(list);
        }

        [HttpGet("GetServiceById")]
        public async Task<IActionResult> GetServiceById(int id)
        {
            var list = await _context.GetServiceByIdAsync(id);
            if (list == null || list.Count == 0) return Ok("Servicio no encontrado");
            return Ok(list[0]);
        }

        [HttpPost("InsertService")]
        public async Task<IActionResult> InsertService(Service service)
        {
            var result = await _context.InsertServiceAsync(service.name);
            return Ok(new { result = result });
        }

        [HttpPut("UpdateService")]
        public async Task<IActionResult> UpdateService(Service service)
        {
            var result = await _context.UpdateServiceAsync(service.id_service, service.name);
            return Ok(new { result = result });
        }

        [HttpPut("ToggleServiceStatus")]
        public async Task<IActionResult> ToggleServiceStatus(int id)
        {
            var result = await _context.ToggleServiceStatusAsync(id);
            return Ok(new { result = result });
        }
    }
}
