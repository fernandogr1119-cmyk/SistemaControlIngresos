using System.Text.Json.Serialization;

namespace SistemaControlIngresos.Models.Model_Reports
{
    public class OfferStatsBySector
    {
        [JsonPropertyName("sector")]
        public string? SECTOR { get; set; }
        [JsonPropertyName("unidades")]
        public int? UNIDADES { get; set; }
        [JsonPropertyName("total_HONORARIOS")]
        public decimal? TOTAL_HONORARIOS { get; set; }
    }
}