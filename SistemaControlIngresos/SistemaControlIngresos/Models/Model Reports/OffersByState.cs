using System.Text.Json.Serialization;

namespace SistemaControlIngresos.Models.Model_Reports
{
    public class OffersByState
    {
        [JsonPropertyName("id_OFFER")]
        public int? ID_OFFER { get; set; }
        [JsonPropertyName("cliente")]
        public string? CLIENTE { get; set; }
        [JsonPropertyName("clasificacion")]
        public string? CLASIFICACION { get; set; }
        [JsonPropertyName("estado")]
        public string? ESTADO { get; set; }
        [JsonPropertyName("honorarios")]
        public decimal? HONORARIOS { get; set; }
        [JsonPropertyName("period")]
        public string? PERIOD { get; set; }
        [JsonPropertyName("date_ENTRY")]
        public DateTime? DATE_ENTRY { get; set; }
        [JsonPropertyName("socio_NAME")]
        public string? SOCIO_NAME { get; set; }
    }
}