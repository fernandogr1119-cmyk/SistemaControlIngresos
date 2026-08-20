using System.ComponentModel.DataAnnotations;

namespace SistemaControlIngresos.Models
{
    public class Contest
    {
        [Key]
        public int id_contest { get; set; }
        public int? id_institution { get; set; }
        public string? institution_name { get; set; }
        public int? contest_year { get; set; }
        public string? procedure_number { get; set; }
        public string? contest_type { get; set; }
        public string? publication { get; set; }
        public decimal? budget { get; set; }
        public int? id_winner { get; set; }
        public string? winner_name { get; set; }
        public DateTime? award_date { get; set; }
    }
}
