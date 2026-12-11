using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SistemaControlIngresos.Data;
using SistemaControlIngresos.Models;
using SistemaControlIngresos.Security;
using System.Threading.Tasks;

namespace SistemaControlIngresos.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [ModulePermission("usuarios_roles")]
    public class UserController : ControllerBase
    {
        private readonly UserDbContext _context;
        private readonly RolePermissionDbContext _roleContext;
        private readonly TokenService _tokenService;

        public UserController(UserDbContext context, RolePermissionDbContext roleContext, TokenService tokenService)
        {
            _context = context;
            _roleContext = roleContext;
            _tokenService = tokenService;
        }

        [HttpGet("GetAllUsers")]
        public async Task<ActionResult<List<User>>> GetAllUsers()
        {
            var users = await _context.GetAllUsersAsync();

            // Solo el Administrador puede ver/editar contraseñas; el resto las recibe vacías.
            if (!User.IsInRole("Administrador"))
            {
                users.ForEach(u => u.password = null);
            }

            return Ok(users);
        }

        [HttpPost("InsertUser")]
        public async Task<IActionResult> InsertUser(User user)
        {
            var result = await _context.InsertUserAsync(user.email!, user.password!, user.job!, user.rol!);
            return Ok(new { result = result });
        }

        [HttpPut("UpdateUserAsync")]
        public async Task<IActionResult> UpdateUserAsync(User user)
        {
            var result = await _context.UpdateUserAsync(user.id_user, user.email!, user.password!, user.job!, user.rol!, user.status!);
            return Ok(new { result = result });
        }

        /// <summary>
        /// Valida las credenciales y devuelve un token firmado junto con el rol
        /// y los permisos vigentes del usuario. Es el único endpoint público.
        /// </summary>
        [AllowAnonymous]
        [HttpPost("Login")]
        public async Task<IActionResult> Login(LoginRequest request)
        {
            if (string.IsNullOrWhiteSpace(request?.email) || string.IsNullOrWhiteSpace(request?.password))
            {
                return Unauthorized(new { result = false, message = "Credenciales incompletas." });
            }

            var isValid = await _context.VerifyUserPasswordAsync(request.email, request.password);
            if (!isValid)
            {
                return Unauthorized(new { result = false, message = "Credenciales incorrectas o usuario inactivo." });
            }

            var users = await _context.GetAllUsersAsync();
            var item = users.FirstOrDefault(u => string.Equals(u.email, request.email, StringComparison.OrdinalIgnoreCase));
            if (item == null)
            {
                return Unauthorized(new { result = false, message = "Usuario no encontrado." });
            }

            var role = string.IsNullOrWhiteSpace(item.rol) ? "Consultor" : item.rol!;
            var permissions = await _roleContext.GetRolePermissionsAsync(role);
            var token = _tokenService.CreateToken(item.email ?? request.email, role, item.job ?? string.Empty);

            return Ok(new
            {
                result = true,
                token,
                email = item.email,
                job = item.job,
                role,
                permissions
            });
        }

        [AllowAnonymous]
        [HttpPost("VerifyUserPassword")]
        public async Task<IActionResult> VerifyUserPassword(User user)
        {
            var result = await _context.VerifyUserPasswordAsync(user.email!, user.password!);
            return Ok(new { result = result });
        }

        [HttpPut("ToggleUserStatus")]
        public async Task<IActionResult> ToggleUserStatus(User user)
        {
            var result = await _context.ToggleUserStatusAsync(user.id_user);
            return Ok(new { result = result });
        }

    }

    public class LoginRequest
    {
        public string? email { get; set; }
        public string? password { get; set; }
    }

}
