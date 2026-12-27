using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using static Buslogix.Common.Shared.Enums;

namespace Buslogix.Features.Students
{
    [Route("[controller]")]
    [ApiController]
    public class StudentsController(IStudentService studentService) : ControllerBase
    {

        [Authorize(Policy = $"{Resources.STUDENT}.{PermissionMode.READ}")]
        [HttpGet]
        public async Task<IActionResult> GetStudents(
            [FromQuery] bool? isActive = null,
            [FromQuery] string? identityDocument = null,
            [FromQuery] string? name = null,
            [FromQuery] string? lastName = null,
            [FromQuery] int? routeId = null,
            [FromQuery] int? gradeId = null,
            [FromQuery] int page = 1,
            [FromQuery] int pageSize = 20)
        {
            int companyId = HttpContext.GetCompanyId();
            PagedResult<Student> students = await studentService.GetStudents(companyId, isActive, identityDocument, name, lastName, routeId, gradeId, page, pageSize);
            return Ok(students);
        }

        [Authorize(Policy = $"{Resources.STUDENT}.{PermissionMode.READ}")]
        [HttpGet("{id:int}")]
        public async Task<IActionResult> GetStudent(int id)
        {
            int companyId = HttpContext.GetCompanyId();
            Student? student = await studentService.GetStudent(companyId, id);
            return student == null ? NotFound() : Ok(student);
        }

        [Authorize(Policy = $"{Resources.STUDENT}.{PermissionMode.READ}")]
        [HttpPost("qr-codes")]
        public async Task<IActionResult> GenerateStudentQrCodes([FromBody] StudentQrCodeRequest request)
        {
            int companyId = HttpContext.GetCompanyId();
            List<QrCodeResponseItem> result = await studentService.GenerateStudentQrCodes(companyId, request.StudentIds, request.Size);
            return Ok(result);
        }

        [Authorize(Policy = $"{Resources.STUDENT}.{PermissionMode.WRITE}")]
        [HttpPost]
        public async Task<IActionResult> InsertStudent([FromBody] Student student)
        {
            int companyId = HttpContext.GetCompanyId();
            try
            {
                int id = await studentService.InsertStudent(companyId, student);
                return id > 0 ? CreatedAtAction(nameof(GetStudent), new { id }, null) : BadRequest();
            }
            catch (IdentityDocumentInUseException ex)
            {
                return Conflict(new Error { Message = ex.Message });
            }
            catch (InactiveRouteException ex)
            {
                return Conflict(new Error { Message = ex.Message });
            }
        }

        [Authorize(Policy = $"{Resources.STUDENT}.{PermissionMode.WRITE}")]
        [HttpPut("{id:int}")]
        public async Task<IActionResult> UpdateStudent(int id, [FromBody] Student student)
        {
            int companyId = HttpContext.GetCompanyId();
            try
            {
                bool updated = await studentService.UpdateStudent(companyId, id, student);
                return updated ? NoContent() : NotFound();
            }
            catch (IdentityDocumentInUseException ex)
            {
                return Conflict(new Error { Message = ex.Message });
            }
            catch (InactiveRouteException ex)
            {
                return Conflict(new Error { Message = ex.Message });
            }
        }

        [Authorize(Policy = $"{Resources.STUDENT}.{PermissionMode.WRITE}")]
        [HttpDelete("{id:int}")]
        public async Task<IActionResult> DeleteStudent(int id, [FromServices] IUserService userService, [FromServices] ILogHandler logHandler)
        {
            int companyId = HttpContext.GetCompanyId();
            if (!await userService.IsCriticalProcessUser(companyId, HttpContext.GetUserId()))
            {
                return Forbid();
            }
            await logHandler.WriteLog($"Critical process: deleting Student {id} by user {HttpContext.GetUserId()} (company {companyId}).", LogType.Warning);
            bool deleted = await studentService.DeleteStudent(companyId, id);
            return deleted ? NoContent() : NotFound();
        }
    }
}