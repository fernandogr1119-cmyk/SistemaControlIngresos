using System.ComponentModel.DataAnnotations;

namespace SistemaControlIngresos.Models
{
    public class Bidder
    {
        [Key]
        public int id_bidder { get; set; }
        public string name { get; set; }
        public string? status { get; set; }
    }
}
