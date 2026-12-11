using System.ComponentModel.DataAnnotations.Schema;

namespace SistemaControlIngresos.Models
{
    public class RolePermission
    {
        [Column("ID_ROLE")] public int id_role { get; set; }
        [Column("ROLE_NAME")] public string? role_name { get; set; }
        [Column("ID_MODULE")] public int id_module { get; set; }
        [Column("MODULE_KEY")] public string? module_key { get; set; }
        [Column("MODULE_NAME")] public string? module_name { get; set; }
        [Column("ROUTE")] public string? route { get; set; }
        [Column("SORT_ORDER")] public int sort_order { get; set; }
        [Column("CAN_VIEW")] public int can_view { get; set; }
        [Column("CAN_CREATE")] public int can_create { get; set; }
        [Column("CAN_EDIT")] public int can_edit { get; set; }
        [Column("CAN_DELETE")] public int can_delete { get; set; }
    }
}
