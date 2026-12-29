using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using static Buslogix.Common.Shared.Enums;

namespace Buslogix.Features.SmsDevices
{
    [Route("sms-devices")]
    [ApiController]
    public class SmsDevicesController(ISmsDeviceService smsDeviceService) : ControllerBase
    {

        [Authorize(Policy = $"{Resources.SMS_DEVICE}.{PermissionMode.READ}")]
        [HttpGet]
        public async Task<IActionResult> GetSmsDevices([FromQuery] bool? isEnabled, [FromQuery] int page = 1, [FromQuery] int pageSize = 20)
        {
            int companyId = HttpContext.GetCompanyId();
            PagedResult<SmsDeviceSummary> smsDevices = await smsDeviceService.GetSmsDevices(companyId, isEnabled, page, pageSize);
            return Ok(smsDevices);
        }

        [Authorize(Policy = $"{Resources.SMS_DEVICE}.{PermissionMode.WRITE}")]
        [HttpPost]
        public async Task<IActionResult> InsertSmsDevice([FromBody] SmsDevice smsDevice)
        {
            int companyId = HttpContext.GetCompanyId();
            try
            {
                SmsDeviceLinkCode? linkCode = await smsDeviceService.InsertSmsDevice(companyId, smsDevice);
                return linkCode != null ? CreatedAtAction(nameof(GetSmsDevices), null, linkCode) : BadRequest();
            }
            catch (ApiUrlNotConfiguredException ex)
            {
                return Conflict(new Error { Message = ex.Message });
            }
            catch (LinkCodeInUseException ex)
            {
                return StatusCode(StatusCodes.Status503ServiceUnavailable, new Error { Message = ex.Message });
            }
        }

        [Authorize(Policy = $"{Resources.SMS_DEVICE}.{PermissionMode.WRITE}")]
        [HttpPost("{id:int}/link-code")]
        public async Task<IActionResult> RenewLinkCode(int id)
        {
            int companyId = HttpContext.GetCompanyId();
            try
            {
                SmsDeviceLinkCode? linkCode = await smsDeviceService.RenewLinkCode(companyId, id);
                return linkCode != null ? Ok(linkCode) : NotFound();
            }
            catch (ApiUrlNotConfiguredException ex)
            {
                return Conflict(new Error { Message = ex.Message });
            }
            catch (LinkCodeInUseException ex)
            {
                return StatusCode(StatusCodes.Status503ServiceUnavailable, new Error { Message = ex.Message });
            }
        }

        // The phone has no credentials yet: the link code is the proof. The answer never says why a code is not valid.
        [AllowAnonymous]
        [HttpPost("link")]
        public async Task<IActionResult> LinkSmsDevice([FromBody] LinkSmsDeviceRequest request)
        {
            LinkedSmsDevice? linkedSmsDevice = await smsDeviceService.LinkSmsDevice(request.LinkCode!);
            return linkedSmsDevice != null
                ? Ok(linkedSmsDevice)
                : NotFound(new Error { Message = "El código no es válido o ya venció." });
        }

        [Authorize(Policy = $"{Resources.SMS_DEVICE}.{PermissionMode.WRITE}")]
        [HttpPut("{id:int}")]
        public async Task<IActionResult> UpdateSmsDevice(int id, [FromBody] SmsDevice smsDevice)
        {
            int companyId = HttpContext.GetCompanyId();
            bool updated = await smsDeviceService.UpdateSmsDevice(companyId, id, smsDevice);
            return updated ? NoContent() : NotFound();
        }

        [Authorize(Policy = $"{Resources.SMS_DEVICE}.{PermissionMode.WRITE}")]
        [HttpDelete("{id:int}")]
        public async Task<IActionResult> DeleteSmsDevice(int id, [FromServices] IUserService userService, [FromServices] ILogHandler logHandler)
        {
            int companyId = HttpContext.GetCompanyId();
            if (!await userService.IsCriticalProcessUser(companyId, HttpContext.GetUserId()))
            {
                return Forbid();
            }
            await logHandler.WriteLog($"Critical process: deleting SmsDevice {id} by user {HttpContext.GetUserId()} (company {companyId}).", LogType.Warning);
            bool deleted = await smsDeviceService.DeleteSmsDevice(companyId, id);
            return deleted ? NoContent() : NotFound();
        }
    }
}
