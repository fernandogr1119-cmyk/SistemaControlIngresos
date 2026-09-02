namespace SistemaControlIngresos.Models.Model_Reports
{
    public class OffersByService
    {
        public int? ID_OFFER { get; set; }
        public string? CLIENTE { get; set; }
        public string? TIPO_OFERTA { get; set; }
        public string? ESTADO { get; set; }
        public decimal? HONORARIOS { get; set; }
        public string? PERIOD { get; set; }
        public DateTime? DATE_ENTRY { get; set; }
        public string? OBSERVATIONS { get; set; }
    }
}
