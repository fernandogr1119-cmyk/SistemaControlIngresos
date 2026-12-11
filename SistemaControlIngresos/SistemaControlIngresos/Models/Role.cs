using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SistemaControlIngresos.Models
{
    public class Role
    {
        [Key]
        [Column("ID_ROLE")] public int id_role { get; set; }
        [Column("NAME")] public string? name { get; set; }
        [Column("STATUS")] public string? status { get; set; }
    }
}
