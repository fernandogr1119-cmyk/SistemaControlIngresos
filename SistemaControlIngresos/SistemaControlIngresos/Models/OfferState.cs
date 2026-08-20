using System.ComponentModel.DataAnnotations;

namespace SistemaControlIngresos.Models
{
    public class OfferState
    {
        [Key]
        public int id_offer_state { get; set; }
        public string name { get; set; }
        public string? status { get; set; }
    }
}
