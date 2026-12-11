using System.Security.Cryptography;
using System.Text;
using System.Text.Json;

namespace SistemaControlIngresos.Security
{
    public class TokenPayload
    {
        public string? email { get; set; }
        public string? role { get; set; }
        public string? job { get; set; }
        public long exp { get; set; }
    }

    /// <summary>
    /// Token firmado (HMAC-SHA256) con la misma forma "cuerpo.firma".
    /// No requiere paquetes externos y permite validar identidad y rol en el backend.
    /// </summary>
    public class TokenService
    {
        private readonly byte[] _secret;
        private readonly int _hours;

        public TokenService(IConfiguration configuration)
        {
            var secret = configuration["Token:Secret"];
            if (string.IsNullOrWhiteSpace(secret) || Encoding.UTF8.GetByteCount(secret) < 32)
            {
                throw new InvalidOperationException(
                    "Token:Secret debe configurarse con al menos 32 bytes mediante configuración segura, por ejemplo Token__Secret.");
            }

            _secret = Encoding.UTF8.GetBytes(secret);
            _hours = int.TryParse(configuration["Token:Hours"], out var hours) && hours > 0 ? hours : 8;
        }

        public string CreateToken(string email, string role, string job)
        {
            var payload = new TokenPayload
            {
                email = email,
                role = role,
                job = job,
                exp = DateTimeOffset.UtcNow.AddHours(_hours).ToUnixTimeSeconds()
            };

            var json = JsonSerializer.SerializeToUtf8Bytes(payload);
            var body = Base64UrlEncode(json);
            return body + "." + Sign(body);
        }

        public TokenPayload? Validate(string? token)
        {
            if (string.IsNullOrWhiteSpace(token)) return null;

            var parts = token.Split('.');
            if (parts.Length != 2) return null;

            var expected = Sign(parts[0]);
            var expectedBytes = Encoding.ASCII.GetBytes(expected);
            var providedBytes = Encoding.ASCII.GetBytes(parts[1]);
            if (expectedBytes.Length != providedBytes.Length ||
                !CryptographicOperations.FixedTimeEquals(expectedBytes, providedBytes))
            {
                return null;
            }

            try
            {
                var payload = JsonSerializer.Deserialize<TokenPayload>(Base64UrlDecode(parts[0]));
                if (payload == null) return null;
                if (payload.exp < DateTimeOffset.UtcNow.ToUnixTimeSeconds()) return null;
                return payload;
            }
            catch
            {
                return null;
            }
        }

        private string Sign(string body)
        {
            using var hmac = new HMACSHA256(_secret);
            return Base64UrlEncode(hmac.ComputeHash(Encoding.ASCII.GetBytes(body)));
        }

        private static string Base64UrlEncode(byte[] data)
        {
            return Convert.ToBase64String(data).TrimEnd('=').Replace('+', '-').Replace('/', '_');
        }

        private static byte[] Base64UrlDecode(string input)
        {
            var value = input.Replace('-', '+').Replace('_', '/');
            switch (value.Length % 4)
            {
                case 2: value += "=="; break;
                case 3: value += "="; break;
            }
            return Convert.FromBase64String(value);
        }
    }
}
