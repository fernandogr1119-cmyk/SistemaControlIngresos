using System.Text.Json.Serialization;

namespace SistemaControlIngresos.Models.Model_Reports
{
    public class ContestMonthlyDetail
    {
        [JsonPropertyName("id_CONTEST")]
        public int? ID_CONTEST { get; set; }
        [JsonPropertyName("procedure_NUMBER")]
        public string? PROCEDURE_NUMBER { get; set; }
        [JsonPropertyName("institucion")]
        public string? INSTITUCION { get; set; }
        [JsonPropertyName("contest_TYPE")]
        public string? CONTEST_TYPE { get; set; }
        [JsonPropertyName("publication")]
        public string? PUBLICATION { get; set; }
        [JsonPropertyName("budget")]
        public decimal? BUDGET { get; set; }
        [JsonPropertyName("ganador")]
        public string? GANADOR { get; set; }
        [JsonPropertyName("contest_YEAR")]
        public int? CONTEST_YEAR { get; set; }
        [JsonPropertyName("award_DATE")]
        public DateTime? AWARD_DATE { get; set; }
    }
}