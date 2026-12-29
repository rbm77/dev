using Buslogix.Features.Companies;
using Buslogix.Features.MessageExtraction.Abstractions;
using Buslogix.Features.MessageExtraction.Ingestion;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using static Buslogix.Common.Shared.Enums;

namespace Buslogix.Features.MessageExtraction
{
    [Route("sms-ingestion")]
    [ApiController]
    public class SmsIngestionController(
        IMessageIngestionQueue messageIngestionQueue,
        ICompanyRepository companyRepository,
        ILogHandler logHandler) : ControllerBase
    {

        [Authorize(AuthenticationSchemes = SmsDeviceAuthenticationHandler.SchemeName)]
        [HttpPost("receive")]
        public async Task<IActionResult> Receive([FromBody] SmsMessageDto dto)
        {
            if (string.IsNullOrWhiteSpace(dto.MessageText)) return BadRequest();

            // An SMS for an inactive company is discarded. The 202 tells the phone not to retry it.
            int companyId = HttpContext.GetCompanyId();
            Company? company = await companyRepository.GetCompany(companyId);
            if (company is not { IsActive: true })
            {
                await logHandler.WriteLog($"SMS discarded: company {companyId} is inactive.", LogType.Warning);
                return Accepted();
            }

            await messageIngestionQueue.Enqueue(
                new IngestionItem(IngestionSource.Sms, companyId, dto.MessageText, DateTime.UtcNow));

            return Accepted();
        }
    }
}
