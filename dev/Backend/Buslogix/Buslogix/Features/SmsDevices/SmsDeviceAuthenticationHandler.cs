using System.Globalization;
using System.Security.Claims;
using System.Text.Encodings.Web;
using Microsoft.AspNetCore.Authentication;
using Microsoft.Extensions.Options;
using static Buslogix.Common.Shared.Enums;

namespace Buslogix.Features.SmsDevices
{
    public class SmsDeviceAuthenticationHandler(
        IOptionsMonitor<AuthenticationSchemeOptions> options,
        ILoggerFactory logger,
        UrlEncoder encoder,
        ISmsDeviceRepository smsDeviceRepository,
        ILogHandler logHandler)
        : AuthenticationHandler<AuthenticationSchemeOptions>(options, logger, encoder)
    {
        public const string SchemeName = "SmsDevice";

        private const string IdHeaderName = "X-Sms-Device-Id";
        private const string TokenHeaderName = "X-Sms-Device-Token";
        private const int TokenLength = 16;

        // A database failure is not caught here: it must answer 500, because the 403 of this scheme stops the phone.
        protected override async Task<AuthenticateResult> HandleAuthenticateAsync()
        {
            string? idHeader = Request.Headers[IdHeaderName].FirstOrDefault();
            string? token = Request.Headers[TokenHeaderName].FirstOrDefault();

            SmsDevice? smsDevice = int.TryParse(idHeader, NumberStyles.None, CultureInfo.InvariantCulture, out int id) && IsTokenFormatValid(token)
                ? await smsDeviceRepository.GetSmsDeviceByCredentials(id, token!)
                : null;
            if (smsDevice == null)
            {
                await logHandler.WriteLog("Invalid SMS device credentials presented.", LogType.Warning);
                return AuthenticateResult.Fail("Invalid SMS device credentials.");
            }

            Context.Items["CompanyId"] = smsDevice.CompanyId;
            await SaveLastSms(smsDevice.Id);

            if (!smsDevice.IsEnabled)
            {
                await logHandler.WriteLog($"SMS rejected: SMS device {smsDevice.Id} is disabled.", LogType.Warning);
                return AuthenticateResult.Fail("The SMS device is disabled.");
            }

            ClaimsIdentity identity = new([new Claim(ClaimTypes.Name, $"{SchemeName} {smsDevice.Id}")], Scheme.Name);
            AuthenticationTicket ticket = new(new ClaimsPrincipal(identity), Scheme.Name);
            return AuthenticateResult.Success(ticket);
        }

        // The phone stops sending only when it receives both the 403 and this code.
        protected override async Task HandleChallengeAsync(AuthenticationProperties properties)
        {
            Response.StatusCode = StatusCodes.Status403Forbidden;
            await Response.WriteAsJsonAsync(new
            {
                code = "SMS_DEVICE_STOPPED",
                message = "El dispositivo no está autorizado para enviar."
            });
        }

        // Any other token would make the database fail instead of returning no rows.
        private static bool IsTokenFormatValid(string? token)
        {
            return token?.Length == TokenLength && token.All(char.IsAsciiLetterOrDigit);
        }

        // The date is only informative, so the SMS is processed even if it cannot be saved.
        private async Task SaveLastSms(int id)
        {
            try
            {
                await smsDeviceRepository.UpdateLastSms(id);
            }
            catch (Exception ex)
            {
                await logHandler.WriteLog($"The last SMS date of SMS device {id} could not be saved.", LogType.Error, ex);
            }
        }
    }
}
