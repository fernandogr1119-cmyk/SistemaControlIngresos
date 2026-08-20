using System.ComponentModel.DataAnnotations;

namespace SistemaControlIngresos.Models
{
    public class OfferType
    {
        [Key]
        public int id_offer_type { get; set; }
        public string? name { get; set; }
        public string? status { get; set; }
    }
}
