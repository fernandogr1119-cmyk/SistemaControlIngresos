using System.Text.Json.Serialization;

namespace SistemaControlIngresos.Models.Model_Reports
{
    public class ServicesNotContracted
    {
        [JsonPropertyName("id_SERVICE")]
        public int? ID_SERVICE { get; set; }
        [JsonPropertyName("servicio")]
        public string? SERVICIO { get; set; }
    }
}
