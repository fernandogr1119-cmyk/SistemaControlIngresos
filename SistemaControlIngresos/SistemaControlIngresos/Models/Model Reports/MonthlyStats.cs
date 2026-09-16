using System.Text.Json.Serialization;

namespace SistemaControlIngresos.Models.Model_Reports
{
    public class MonthlyStats
    {
        [JsonPropertyName("mes")]
        public int? MES { get; set; }
        [JsonPropertyName("nombre_MES")]
        public string? NOMBRE_MES { get; set; }
        [JsonPropertyName("unidades")]
        public int? UNIDADES { get; set; }
        [JsonPropertyName("total_DESPACHADO")]
        public decimal? TOTAL_DESPACHADO { get; set; }
        [JsonPropertyName("total_APROBADO")]
        public decimal? TOTAL_APROBADO { get; set; }
        [JsonPropertyName("total_RECHAZADO")]
        public decimal? TOTAL_RECHAZADO { get; set; }
        [JsonPropertyName("total_CALIENTES")]
        public decimal? TOTAL_CALIENTES { get; set; }
        [JsonPropertyName("total_PENDIENTES")]
        public decimal? TOTAL_PENDIENTES { get; set; }
    }
}