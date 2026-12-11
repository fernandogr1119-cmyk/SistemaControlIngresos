using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SistemaControlIngresos.Models
{
    public class ModuleItem
    {
        [Key]
        [Column("ID_MODULE")] public int id_module { get; set; }
        [Column("MODULE_KEY")] public string? module_key { get; set; }
        [Column("NAME")] public string? name { get; set; }
        [Column("ROUTE")] public string? route { get; set; }
        [Column("SORT_ORDER")] public int sort_order { get; set; }
    }
}
