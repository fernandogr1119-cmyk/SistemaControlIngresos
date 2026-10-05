using System.ComponentModel.DataAnnotations;

namespace SistemaControlIngresos.Models
{
    public class Socio
    {
        [Key]
        public int id_socio { get; set; }
        public string name { get; set; }
        public string? status { get; set; }
    }
}