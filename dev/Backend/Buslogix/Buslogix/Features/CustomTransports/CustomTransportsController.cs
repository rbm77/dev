using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using static Buslogix.Common.Shared.Enums;

namespace Buslogix.Features.CustomTransports
{
    [Route("custom-transports")]
    [ApiController]
    public class CustomTransportsController(ICustomTransportRepository customTransportRepository, IVehicleRepository vehicleRepository, IEmployeeRepository employeeRepository) : ControllerBase
    {

        [Authorize(Policy = $"{Resources.CUSTOM_TRANSPORT}.{PermissionMode.READ}")]
        [HttpGet("pending")]
        public async Task<IActionResult> GetPendingCustomTransports(
            [FromQuery] int? vehicleId = null,
            [FromQuery] int? driverId = null,
            [FromQuery] int page = 1,
            [FromQuery] int pageSize = 20)
        {
            int companyId = HttpContext.GetCompanyId();
            PagedResult<CustomTransport> customTransports = await customTransportRepository.GetPendingCustomTransports(companyId, vehicleId, driverId, page, pageSize);
            return Ok(customTransports);
        }

        [Authorize(Policy = $"{Resources.CUSTOM_TRANSPORT}.{PermissionMode.READ}")]
        [HttpGet("completed")]
        public async Task<IActionResult> GetCompletedCustomTransports(
            [FromQuery] int? vehicleId = null,
            [FromQuery] int? driverId = null,
            [FromQuery] int page = 1,
            [FromQuery] int pageSize = 20)
        {
            int companyId = HttpContext.GetCompanyId();
            PagedResult<CustomTransport> customTransports = await customTransportRepository.GetCompletedCustomTransports(companyId, vehicleId, driverId, page, pageSize);
            return Ok(customTransports);
        }

        [Authorize(Policy = $"{Resources.CUSTOM_TRANSPORT}.{PermissionMode.READ}")]
        [HttpGet("{id:int}")]
        public async Task<IActionResult> GetCustomTransport(int id)
        {
            int companyId = HttpContext.GetCompanyId();
            CustomTransport? customTransport = await customTransportRepository.GetCustomTransport(companyId, id);
            return customTransport == null ? NotFound() : Ok(customTransport);
        }

        [Authorize(Policy = $"{Resources.CUSTOM_TRANSPORT}.{PermissionMode.WRITE}")]
        [HttpPost]
        public async Task<IActionResult> InsertCustomTransport([FromBody] CustomTransport customTransport)
        {
            if (customTransport.ScheduledDate == null)
            {
                return BadRequest(new Error { Message = "Scheduled date is required." });
            }
            if (InvalidDataMessage(customTransport) is { } message)
            {
                return BadRequest(new Error { Message = message });
            }
            int companyId = HttpContext.GetCompanyId();
            if (await vehicleRepository.IsVehicleInactive(companyId, customTransport.VehicleId))
            {
                return Conflict(new Error { Message = VehicleRepositoryExtensions.InactiveVehicleMessage });
            }
            if (await employeeRepository.IsEmployeeInactive(companyId, customTransport.DriverId))
            {
                return Conflict(new Error { Message = EmployeeRepositoryExtensions.InactiveDriverMessage });
            }
            int id = await customTransportRepository.InsertCustomTransport(companyId, customTransport);
            return id > 0 ? CreatedAtAction(nameof(GetCustomTransport), new { id }, null) : BadRequest();
        }

        [Authorize(Policy = $"{Resources.CUSTOM_TRANSPORT}.{PermissionMode.WRITE}")]
        [HttpPut("{id:int}")]
        public async Task<IActionResult> UpdateCustomTransport(int id, [FromBody] CustomTransport customTransport, [FromServices] IUserService userService, [FromServices] ILogHandler logHandler)
        {
            int companyId = HttpContext.GetCompanyId();
            if (!await userService.IsCriticalProcessUser(companyId, HttpContext.GetUserId()))
            {
                return Forbid();
            }
            if (InvalidDataMessage(customTransport) is { } message)
            {
                return BadRequest(new Error { Message = message });
            }
            if (await vehicleRepository.IsVehicleInactive(companyId, customTransport.VehicleId)
                && await customTransportRepository.GetCustomTransport(companyId, id) is { } current
                && current.VehicleId != customTransport.VehicleId)
            {
                return Conflict(new Error { Message = VehicleRepositoryExtensions.InactiveVehicleMessage });
            }
            if (await employeeRepository.IsEmployeeInactive(companyId, customTransport.DriverId)
                && await customTransportRepository.GetCustomTransport(companyId, id) is { } currentRecord
                && currentRecord.DriverId != customTransport.DriverId)
            {
                return Conflict(new Error { Message = EmployeeRepositoryExtensions.InactiveDriverMessage });
            }
            await logHandler.WriteLog($"Critical process: updating CustomTransport {id} by user {HttpContext.GetUserId()} (company {companyId}).", LogType.Warning);
            bool updated = (await customTransportRepository.UpdateCustomTransport(companyId, id, customTransport)) > 0;
            return updated ? NoContent() : NotFound();
        }

        [Authorize(Policy = $"{Resources.CUSTOM_TRANSPORT}.{PermissionMode.WRITE}")]
        [HttpDelete("{id:int}")]
        public async Task<IActionResult> DeleteCustomTransport(int id, [FromServices] IUserService userService, [FromServices] ILogHandler logHandler)
        {
            int companyId = HttpContext.GetCompanyId();
            if (!await userService.IsCriticalProcessUser(companyId, HttpContext.GetUserId()))
            {
                return Forbid();
            }
            await logHandler.WriteLog($"Critical process: deleting CustomTransport {id} by user {HttpContext.GetUserId()} (company {companyId}).", LogType.Warning);
            bool deleted = (await customTransportRepository.DeleteCustomTransport(companyId, id)) > 0;
            return deleted ? NoContent() : NotFound();
        }

        [Authorize(Policy = $"{Resources.CUSTOM_TRANSPORT}.{PermissionMode.WRITE}")]
        [HttpPut("{id:int}/complete")]
        public async Task<IActionResult> CompleteCustomTransport(int id, [FromBody] CustomTransport customTransport)
        {
            if (customTransport.CompletedDate == null)
            {
                return BadRequest(new Error { Message = "Completed date is required." });
            }
            if (customTransport.CompletedDate > BusinessDate.Today)
            {
                return BadRequest(new Error { Message = "Completed date cannot be in the future." });
            }
            int companyId = HttpContext.GetCompanyId();
            bool completed = (await customTransportRepository.CompleteCustomTransport(companyId, id, customTransport)) > 0;
            return completed ? NoContent() : NotFound();
        }

        // Checked here and not with attributes on the model: completing a transport sends the same model without an amount.
        private static string? InvalidDataMessage(CustomTransport customTransport) =>
            !MoneyAttribute.IsValidAmount(customTransport.Amount) ? MoneyAttribute.InvalidAmountMessage
            : customTransport.Description?.Length > 150 ? "The description cannot be longer than 150 characters."
            : null;
    }
}