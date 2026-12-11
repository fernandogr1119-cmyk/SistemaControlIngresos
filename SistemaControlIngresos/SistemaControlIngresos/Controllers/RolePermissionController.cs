using Microsoft.AspNetCore.Mvc;
using SistemaControlIngresos.Security;
using SistemaControlIngresos.Data;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [ModulePermission("usuarios_roles")]
    public class RolePermissionController : ControllerBase
    {
        private readonly RolePermissionDbContext _context;

        public RolePermissionController(RolePermissionDbContext context)
        {
            _context = context;
        }

        [HttpGet("GetRoles")]
        public async Task<IActionResult> GetRoles()
        {
            var list = await _context.GetRolesAsync();
            return Ok(list);
        }

        [HttpGet("GetModules")]
        public async Task<IActionResult> GetModules()
        {
            var list = await _context.GetModulesAsync();
            return Ok(list);
        }

        [HttpGet("GetRolePermissions")]
        public async Task<IActionResult> GetRolePermissions(string roleName)
        {
            var list = await _context.GetRolePermissionsAsync(roleName);
            return Ok(list);
        }

        [HttpGet("GetAllRolePermissions")]
        public async Task<IActionResult> GetAllRolePermissions()
        {
            var list = await _context.GetAllRolePermissionsAsync();
            return Ok(list);
        }

        [HttpPut("UpsertRolePermission")]
        public async Task<IActionResult> UpsertRolePermission(RolePermission permission)
        {
            var result = await _context.UpsertRolePermissionAsync(permission);
            return Ok(new { result = result });
        }

        [HttpPost("SaveRolePermissions")]
        public async Task<IActionResult> SaveRolePermissions(List<RolePermission> permissions)
        {
            foreach (var p in permissions)
            {
                await _context.UpsertRolePermissionAsync(p);
            }
            return Ok(new { result = true });
        }
    }
}
