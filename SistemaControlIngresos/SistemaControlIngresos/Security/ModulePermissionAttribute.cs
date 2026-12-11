namespace SistemaControlIngresos.Security
{
    /// <summary>
    /// Indica el módulo (o módulos) de la matriz de permisos que protegen un controlador.
    /// Si no se especifica Action, se deduce del verbo HTTP:
    /// GET = view, POST = create, PUT/PATCH = edit, DELETE = delete.
    /// </summary>
    [AttributeUsage(AttributeTargets.Class | AttributeTargets.Method, AllowMultiple = false)]
    public class ModulePermissionAttribute : Attribute
    {
        public string[] Modules { get; }
        public string? Action { get; set; }

        public ModulePermissionAttribute(params string[] modules)
        {
            Modules = modules ?? Array.Empty<string>();
        }
    }

    /// <summary>
    /// Permite cualquier usuario autenticado, sin validar la matriz de permisos.
    /// Útil para acciones transversales como registrar la bitácora.
    /// </summary>
    [AttributeUsage(AttributeTargets.Class | AttributeTargets.Method, AllowMultiple = false)]
    public class AllowAuthenticatedAttribute : Attribute
    {
    }
}
