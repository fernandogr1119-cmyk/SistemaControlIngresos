using System.ComponentModel.DataAnnotations;

namespace SistemaControlIngresos.Models
{
    public class ContestBidder
    {
        [Key]
        public int id_bidder { get; set; }
        public string? bidder_name { get; set; }
        public decimal? bid_mount { get; set; }
    }
}
