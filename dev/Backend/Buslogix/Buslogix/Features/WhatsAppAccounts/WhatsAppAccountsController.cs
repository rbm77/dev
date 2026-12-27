using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using static Buslogix.Common.Shared.Enums;

namespace Buslogix.Features.WhatsAppAccounts
{
    [Route("whatsapp-accounts")]
    [ApiController]
    public class WhatsAppAccountsController(IWhatsAppAccountRepository whatsAppAccountRepository) : ControllerBase
    {

        [Authorize(Policy = $"{Resources.WHATSAPP_ACCOUNT}.{PermissionMode.READ}")]
        [HttpGet]
        public async Task<IActionResult> GetWhatsAppAccounts([FromQuery] bool? isActive, [FromQuery] int page = 1, [FromQuery] int pageSize = 20)
        {
            int companyId = HttpContext.GetCompanyId();
            PagedResult<WhatsAppAccount> whatsAppAccounts = await whatsAppAccountRepository.GetWhatsAppAccounts(companyId, isActive, page, pageSize);

            PagedResult<WhatsAppAccountSummary> response = new()
            {
                Items = whatsAppAccounts.Items.Select(WhatsAppAccountSummary.FromAccount).ToList(),
                TotalCount = whatsAppAccounts.TotalCount,
                Page = whatsAppAccounts.Page,
                PageSize = whatsAppAccounts.PageSize
            };

            return Ok(response);
        }

        [Authorize(Policy = $"{Resources.WHATSAPP_ACCOUNT}.{PermissionMode.WRITE}")]
        [HttpPost]
        public async Task<IActionResult> InsertWhatsAppAccount([FromBody] WhatsAppAccount whatsAppAccount)
        {
            int companyId = HttpContext.GetCompanyId();
            try
            {
                int id = await whatsAppAccountRepository.InsertWhatsAppAccount(companyId, whatsAppAccount);
                return id > 0 ? CreatedAtAction(nameof(GetWhatsAppAccounts), null, null) : BadRequest();
            }
            catch (PhoneNumberIdInUseException ex)
            {
                return Conflict(new Error { Message = ex.Message });
            }
        }

        [Authorize(Policy = $"{Resources.WHATSAPP_ACCOUNT}.{PermissionMode.WRITE}")]
        [HttpPut("{id:int}")]
        public async Task<IActionResult> UpdateWhatsAppAccount(int id, [FromBody] WhatsAppAccount whatsAppAccount)
        {
            int companyId = HttpContext.GetCompanyId();
            try
            {
                bool updated = (await whatsAppAccountRepository.UpdateWhatsAppAccount(companyId, id, whatsAppAccount)) > 0;
                return updated ? NoContent() : NotFound();
            }
            catch (PhoneNumberIdInUseException ex)
            {
                return Conflict(new Error { Message = ex.Message });
            }
        }

        [Authorize(Policy = $"{Resources.WHATSAPP_ACCOUNT}.{PermissionMode.WRITE}")]
        [HttpDelete("{id:int}")]
        public async Task<IActionResult> DeleteWhatsAppAccount(int id, [FromServices] IUserService userService, [FromServices] ILogHandler logHandler)
        {
            int companyId = HttpContext.GetCompanyId();
            if (!await userService.IsCriticalProcessUser(companyId, HttpContext.GetUserId()))
            {
                return Forbid();
            }
            await logHandler.WriteLog($"Critical process: deleting WhatsAppAccount {id} by user {HttpContext.GetUserId()} (company {companyId}).", LogType.Warning);
            bool deleted = (await whatsAppAccountRepository.DeleteWhatsAppAccount(companyId, id)) > 0;
            return deleted ? NoContent() : NotFound();
        }
    }
}
