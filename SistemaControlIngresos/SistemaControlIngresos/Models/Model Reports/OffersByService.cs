using System.Text.Json.Serialization;

namespace SistemaControlIngresos.Models.Model_Reports
{
    public class OffersByService
    {
        [JsonPropertyName("id_OFFER")]
        public int? ID_OFFER { get; set; }
        [JsonPropertyName("cliente")]
        public string? CLIENTE { get; set; }
        [JsonPropertyName("tipo_OFERTA")]
        public string? TIPO_OFERTA { get; set; }
        [JsonPropertyName("estado")]
        public string? ESTADO { get; set; }
        [JsonPropertyName("honorarios")]
        public decimal? HONORARIOS { get; set; }
        [JsonPropertyName("period")]
        public string? PERIOD { get; set; }
        [JsonPropertyName("date_ENTRY")]
        public DateTime? DATE_ENTRY { get; set; }
        [JsonPropertyName("observations")]
        public string? OBSERVATIONS { get; set; }
        [JsonPropertyName("socio_NAME")]
        public string? SOCIO_NAME { get; set; }
    }
}
