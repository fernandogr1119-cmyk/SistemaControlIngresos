namespace SistemaControlIngresos.Models.Model_Reports
{
    public class ContestsByService
    {
        public int? ID_CONTEST { get; set; }
        public string? PROCEDURE_NUMBER { get; set; }
        public string? INSTITUCION { get; set; }
        public string? CONTEST_TYPE { get; set; }
        public string? PUBLICATION { get; set; }
        public decimal? BUDGET { get; set; }
        public string? GANADOR { get; set; }
        public int? CONTEST_YEAR { get; set; }
        public DateTime? AWARD_DATE { get; set; }
    }
}
