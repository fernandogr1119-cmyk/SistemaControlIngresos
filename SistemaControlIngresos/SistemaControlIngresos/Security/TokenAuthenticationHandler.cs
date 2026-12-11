using Microsoft.AspNetCore.Authentication;
using Microsoft.Extensions.Options;
using System.Security.Claims;
using System.Text.Encodings.Web;

namespace SistemaControlIngresos.Security
{
    public class TokenAuthenticationHandler : AuthenticationHandler<AuthenticationSchemeOptions>
    {
        public const string SchemeName = "TokenAuth";

        private readonly TokenService _tokenService;

        public TokenAuthenticationHandler(
            IOptionsMonitor<AuthenticationSchemeOptions> options,
            ILoggerFactory logger,
            UrlEncoder encoder,
            ISystemClock clock,
            TokenService tokenService)
            : base(options, logger, encoder, clock)
        {
            _tokenService = tokenService;
        }

        protected override Task<AuthenticateResult> HandleAuthenticateAsync()
        {
            var header = Request.Headers["Authorization"].ToString();
            if (string.IsNullOrWhiteSpace(header) ||
                !header.StartsWith("Bearer ", StringComparison.OrdinalIgnoreCase))
            {
                return Task.FromResult(AuthenticateResult.NoResult());
            }

            var payload = _tokenService.Validate(header.Substring("Bearer ".Length).Trim());
            if (payload == null)
            {
                return Task.FromResult(AuthenticateResult.Fail("Token inválido o expirado"));
            }

            var claims = new[]
            {
                new Claim(ClaimTypes.NameIdentifier, payload.email ?? string.Empty),
                new Claim(ClaimTypes.Email, payload.email ?? string.Empty),
                new Claim(ClaimTypes.Role, payload.role ?? string.Empty),
                new Claim("job", payload.job ?? string.Empty)
            };

            var identity = new ClaimsIdentity(claims, SchemeName);
            var principal = new ClaimsPrincipal(identity);
            var ticket = new AuthenticationTicket(principal, SchemeName);
            return Task.FromResult(AuthenticateResult.Success(ticket));
        }
    }
}
