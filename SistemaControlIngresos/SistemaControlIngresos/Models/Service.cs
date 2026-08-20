using System.ComponentModel.DataAnnotations;

namespace SistemaControlIngresos.Models
{
    public class Service
    {
        [Key]
        public int id_service { get; set; }
        public string? name { get; set; }
        public string? status { get; set; }
    }
}
