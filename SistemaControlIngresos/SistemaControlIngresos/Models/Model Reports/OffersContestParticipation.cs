using System.Text.Json.Serialization;

namespace SistemaControlIngresos.Models.Model_Reports
{
    public class OffersContestParticipation
    {
        [JsonPropertyName("id_CONTEST")]
        public int? ID_CONTEST { get; set; }
        [JsonPropertyName("procedure_NUMBER")]
        public string? PROCEDURE_NUMBER { get; set; }
        [JsonPropertyName("institucion")]
        public string? INSTITUCION { get; set; }
        [JsonPropertyName("presupuesto")]
        public decimal? PRESUPUESTO { get; set; }
        [JsonPropertyName("monto_OFERTADO")]
        public decimal? MONTO_OFERTADO { get; set; }
        [JsonPropertyName("resultado")]
        public string? RESULTADO { get; set; }
        [JsonPropertyName("fecha")]
        public DateTime? FECHA { get; set; }
    }
}