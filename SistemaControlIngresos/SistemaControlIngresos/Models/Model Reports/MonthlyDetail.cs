using System.Text.Json.Serialization;

namespace SistemaControlIngresos.Models.Model_Reports
{
    public class MonthlyDetail
    {
        [JsonPropertyName("id_OFFER")]
        public int? ID_OFFER { get; set; }
        [JsonPropertyName("cliente")]
        public string? CLIENTE { get; set; }
        [JsonPropertyName("honorarios")]
        public decimal? HONORARIOS { get; set; }
        [JsonPropertyName("tipo")]
        public string? TIPO { get; set; }
        [JsonPropertyName("estado")]
        public string? ESTADO { get; set; }
        [JsonPropertyName("period")]
        public string? PERIOD { get; set; }
        [JsonPropertyName("fecha")]
        public DateTime? FECHA { get; set; }
        [JsonPropertyName("socio_NAME")]
        public string? SOCIO_NAME { get; set; }
    }
}