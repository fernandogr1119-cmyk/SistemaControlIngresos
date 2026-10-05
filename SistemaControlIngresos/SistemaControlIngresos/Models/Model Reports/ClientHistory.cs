using System.Text.Json.Serialization;

namespace SistemaControlIngresos.Models.Model_Reports
{
    public class ClientHistory
    {
        [JsonPropertyName("origen")]
        public string? ORIGEN { get; set; }
        [JsonPropertyName("id_REGISTRO")]
        public int? ID_REGISTRO { get; set; }
        [JsonPropertyName("detalle")]
        public string? DETALLE { get; set; }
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