using Microsoft.EntityFrameworkCore;
using MySqlConnector;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Data
{
    public class RolePermissionDbContext : DbContext
    {
        public RolePermissionDbContext(DbContextOptions<RolePermissionDbContext> options) : base(options) { }

        public DbSet<Role> Roles { get; set; }
        public DbSet<ModuleItem> Modules { get; set; }
        public DbSet<RolePermission> RolePermissions { get; set; }

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            modelBuilder.Entity<RolePermission>().HasNoKey();
            base.OnModelCreating(modelBuilder);
        }

        public async Task<List<Role>> GetRolesAsync()
        {
            return await Roles.FromSqlRaw("CALL GetRoles()").ToListAsync();
        }

        public async Task<List<ModuleItem>> GetModulesAsync()
        {
            return await Modules.FromSqlRaw("CALL GetModules()").ToListAsync();
        }

        public async Task<List<RolePermission>> GetRolePermissionsAsync(string roleName)
        {
            return await RolePermissions.FromSqlRaw("CALL GetRolePermissions(@p_role_name)",
                new MySqlParameter("@p_role_name", roleName)).ToListAsync();
        }

        public async Task<List<RolePermission>> GetAllRolePermissionsAsync()
        {
            return await RolePermissions.FromSqlRaw("CALL GetAllRolePermissions()").ToListAsync();
        }

        public async Task<bool> UpsertRolePermissionAsync(RolePermission p)
        {
            var rows = await Database.ExecuteSqlRawAsync(
                "CALL UpsertRolePermission(@p_id_role, @p_id_module, @p_can_view, @p_can_create, @p_can_edit, @p_can_delete)",
                new MySqlParameter("@p_id_role", p.id_role),
                new MySqlParameter("@p_id_module", p.id_module),
                new MySqlParameter("@p_can_view", p.can_view),
                new MySqlParameter("@p_can_create", p.can_create),
                new MySqlParameter("@p_can_edit", p.can_edit),
                new MySqlParameter("@p_can_delete", p.can_delete)
            );
            return rows >= 0;
        }

        /// <summary>
        /// Devuelve true si el rol tiene habilitada la acción indicada sobre el módulo.
        /// La columna se elige de una lista blanca para evitar inyección SQL.
        /// </summary>
        public async Task<bool> HasPermissionAsync(string roleName, string moduleKey, string action)
        {
            var column = action switch
            {
                "view" => "CAN_VIEW",
                "create" => "CAN_CREATE",
                "edit" => "CAN_EDIT",
                "delete" => "CAN_DELETE",
                _ => "CAN_VIEW"
            };

            var connection = Database.GetDbConnection();
            if (connection.State != System.Data.ConnectionState.Open)
            {
                await Database.OpenConnectionAsync();
            }

            await using var command = connection.CreateCommand();
            command.CommandText = $@"SELECT COUNT(*)
                FROM ROLE_PERMISSIONS rp
                INNER JOIN ROLES r ON r.ID_ROLE = rp.ID_ROLE
                INNER JOIN MODULES m ON m.ID_MODULE = rp.ID_MODULE
                WHERE r.NAME = @role AND m.MODULE_KEY = @module AND rp.{column} = 1";

            var roleParam = command.CreateParameter();
            roleParam.ParameterName = "@role";
            roleParam.Value = roleName;
            command.Parameters.Add(roleParam);

            var moduleParam = command.CreateParameter();
            moduleParam.ParameterName = "@module";
            moduleParam.Value = moduleKey;
            command.Parameters.Add(moduleParam);

            var result = await command.ExecuteScalarAsync();
            return Convert.ToInt32(result) > 0;
        }
    }
}
