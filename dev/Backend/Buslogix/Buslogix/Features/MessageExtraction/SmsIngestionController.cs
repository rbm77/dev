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

        [Authorize(AuthenticationSchemes = ServiceAuth.SchemeName)]
        [HttpPost("receive")]
        public async Task<IActionResult> Receive([FromBody] SmsMessageDto dto)
        {
            if (HttpContext.GetServiceName() != "SmsIngestionService") return Forbid();
            if (string.IsNullOrWhiteSpace(dto.MessageText)) return BadRequest();

            // An SMS for an unknown or inactive company is discarded. The 202 tells the phone not to retry it.
            Company? company = await companyRepository.GetCompany(dto.CompanyId);
            if (company == null || !company.IsActive)
            {
                string reason = company == null ? "does not exist" : "is inactive";
                await logHandler.WriteLog($"SMS discarded: company {dto.CompanyId} {reason}.", LogType.Warning);
                return Accepted();
            }

            await messageIngestionQueue.Enqueue(
                new IngestionItem(IngestionSource.Sms, dto.CompanyId, dto.MessageText, DateTime.UtcNow));

            return Accepted();
        }
    }
}
