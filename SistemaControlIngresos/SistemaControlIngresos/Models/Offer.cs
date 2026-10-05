using System.ComponentModel.DataAnnotations;

namespace SistemaControlIngresos.Models
{
    public class Offer
    {
        [Key]
        public int id_offer { get; set; }
        public int id_client { get; set; }
        public string? client_name { get; set; }
        public int id_offer_type { get; set; }
        public string? offer_type_name { get; set; }
        public int id_offer_state { get; set; }
        public string? offer_state_name { get; set; }
        public int? id_socio { get; set; }
        public string? socio_name { get; set; }
        public string? contact_name { get; set; }
        public string? contact_phone { get; set; }
        public string? contact_email { get; set; }
        public decimal honorarios { get; set; }
        public string? period { get; set; }
        public string? observations { get; set; }
        public DateTime? date_entry { get; set; }
    }
}
