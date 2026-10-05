using System.Text.Json.Serialization;

namespace SistemaControlIngresos.Models.Model_Reports
{
    public class ContestStatsBySector
    {
        [JsonPropertyName("sector")]
        public string? SECTOR { get; set; }
        [JsonPropertyName("unidades")]
        public int? UNIDADES { get; set; }
        [JsonPropertyName("total_PRESUPUESTO")]
        public decimal? TOTAL_PRESUPUESTO { get; set; }
    }
}