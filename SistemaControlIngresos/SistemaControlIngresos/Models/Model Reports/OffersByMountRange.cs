using System.Text.Json.Serialization;

namespace SistemaControlIngresos.Models.Model_Reports
{
    public class OffersByMountRange
    {
        [JsonPropertyName("origen")]
        public string? ORIGEN { get; set; }
        [JsonPropertyName("id_REGISTRO")]
        public int? ID_REGISTRO { get; set; }
        [JsonPropertyName("cliente")]
        public string? CLIENTE { get; set; }
        [JsonPropertyName("tipo")]
        public string? TIPO { get; set; }
        [JsonPropertyName("estado")]
        public string? ESTADO { get; set; }
        [JsonPropertyName("monto")]
        public decimal? MONTO { get; set; }
        [JsonPropertyName("fecha")]
        public DateTime? FECHA { get; set; }
        [JsonPropertyName("socio_NAME")]
        public string? SOCIO_NAME { get; set; }
    }
}