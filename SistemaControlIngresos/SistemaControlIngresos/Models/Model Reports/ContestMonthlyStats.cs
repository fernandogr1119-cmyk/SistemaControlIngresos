using System.Text.Json.Serialization;

namespace SistemaControlIngresos.Models.Model_Reports
{
    public class ContestMonthlyStats
    {
        [JsonPropertyName("mes")]
        public int? MES { get; set; }
        [JsonPropertyName("nombre_MES")]
        public string? NOMBRE_MES { get; set; }
        [JsonPropertyName("unidades")]
        public int? UNIDADES { get; set; }
        [JsonPropertyName("total_PRESUPUESTO")]
        public decimal? TOTAL_PRESUPUESTO { get; set; }
        [JsonPropertyName("total_ADJUDICADO")]
        public decimal? TOTAL_ADJUDICADO { get; set; }
        [JsonPropertyName("total_SIN_ADJUDICAR")]
        public decimal? TOTAL_SIN_ADJUDICAR { get; set; }
        [JsonPropertyName("ganados")]
        public int? GANADOS { get; set; }
    }
}