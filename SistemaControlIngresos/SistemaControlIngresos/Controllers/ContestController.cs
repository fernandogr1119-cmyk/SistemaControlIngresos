using Microsoft.AspNetCore.Mvc;
using SistemaControlIngresos.Security;
using SistemaControlIngresos.Data;
using SistemaControlIngresos.Models;

namespace SistemaControlIngresos.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [ModulePermission("concursos_publicos")]
    public class ContestController : ControllerBase
    {
        private readonly ContestDbContext _context;

        public ContestController(ContestDbContext context)
        {
            _context = context;
        }

        [HttpGet("GetAllContests")]
        public async Task<IActionResult> GetAllContests()
        {
            var list = await _context.GetAllContestsAsync();
            return Ok(list);
        }

        [HttpGet("GetContestById")]
        public async Task<IActionResult> GetContestById(int id)
        {
            var list = await _context.GetContestByIdAsync(id);
            if (list == null || list.Count == 0) return Ok("Concurso no encontrado");
            return Ok(list[0]);
        }

        [HttpPost("InsertContest")]
        public async Task<IActionResult> InsertContest([FromBody] ContestInsertDto dto)
        {
            if (dto == null)
                return BadRequest("Payload invÃ¡lido.");

            var result = await _context.InsertContestAsync(
                dto.id_institution,
                dto.contest_year,
                dto.procedure_number,
                dto.contest_type,
                dto.publication,
                dto.budget,
                dto.id_winner,
                dto.award_date
            );

            return Ok(new { result = result });
        }

        [HttpPut("UpdateContest")]
        public async Task<IActionResult> UpdateContest([FromBody] ContestUpdateDto dto)
        {
            if (dto == null)
                return BadRequest("Payload invÃ¡lido.");

            var result = await _context.UpdateContestAsync(
                dto.id_contest,
                dto.id_institution,
                dto.contest_year,
                dto.procedure_number,
                dto.contest_type,
                dto.publication,
                dto.budget,
                dto.id_winner,
                dto.award_date
            );

            return Ok(new { result = result });
        }

        [HttpDelete("DeleteContest")]
        public async Task<IActionResult> DeleteContest(int id)
        {
            var result = await _context.DeleteContestAsync(id);
            return Ok(new { result = result });
        }
    }
}
