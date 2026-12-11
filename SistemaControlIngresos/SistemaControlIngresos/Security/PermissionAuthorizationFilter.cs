using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Controllers;
using Microsoft.AspNetCore.Mvc.Filters;
using SistemaControlIngresos.Data;
using System.Reflection;
using System.Security.Claims;

namespace SistemaControlIngresos.Security
{
    /// <summary>
    /// Valida en el backend la matriz ROLE_PERMISSIONS para cada endpoint anotado
    /// con ModulePermissionAttribute. El rol Administrador siempre tiene control total.
    /// </summary>
    public class PermissionAuthorizationFilter : IAsyncAuthorizationFilter
    {
        private readonly RolePermissionDbContext _context;

        public PermissionAuthorizationFilter(RolePermissionDbContext context)
        {
            _context = context;
        }

        public async Task OnAuthorizationAsync(AuthorizationFilterContext context)
        {
            var endpoint = context.HttpContext.GetEndpoint();
            if (endpoint?.Metadata.GetMetadata<IAllowAnonymous>() != null) return;

            if (!(context.ActionDescriptor is ControllerActionDescriptor descriptor)) return;

            if (descriptor.MethodInfo.GetCustomAttribute<AllowAuthenticatedAttribute>() != null ||
                descriptor.ControllerTypeInfo.GetCustomAttribute<AllowAuthenticatedAttribute>() != null)
            {
                return;
            }

            var attribute = descriptor.MethodInfo.GetCustomAttribute<ModulePermissionAttribute>()
                            ?? descriptor.ControllerTypeInfo.GetCustomAttribute<ModulePermissionAttribute>();
            if (attribute == null || attribute.Modules.Length == 0) return;

            var user = context.HttpContext.User;
            if (user?.Identity?.IsAuthenticated != true)
            {
                context.Result = new UnauthorizedResult();
                return;
            }

            var role = user.FindFirst(ClaimTypes.Role)?.Value ?? string.Empty;
            if (string.Equals(role, "Administrador", StringComparison.OrdinalIgnoreCase))
            {
                return;
            }

            var action = attribute.Action ?? GetAction(context.HttpContext.Request.Method);
            foreach (var module in attribute.Modules)
            {
                if (await _context.HasPermissionAsync(role, module, action))
                {
                    return;
                }
            }

            context.Result = new ForbidResult();
        }

        private static string GetAction(string method)
        {
            return method.ToUpperInvariant() switch
            {
                "GET" => "view",
                "POST" => "create",
                "PUT" => "edit",
                "PATCH" => "edit",
                "DELETE" => "delete",
                _ => "view"
            };
        }
    }
}
