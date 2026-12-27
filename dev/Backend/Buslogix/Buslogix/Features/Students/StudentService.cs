using System.Text.Json;
using static Buslogix.Common.Shared.Enums;

namespace Buslogix.Features.Students
{
    public class StudentService(IStudentRepository studentRepository, IRouteRepository routeRepository, IQrCodeService qrCodeService) : IStudentService
    {

        public async Task<Student?> GetStudent(int companyId, int id)
        {
            return await studentRepository.GetStudent(companyId, id);
        }

        public async Task<List<QrCodeResponseItem>> GenerateStudentQrCodes(int companyId, List<int> studentIds, int size)
        {
            string idsJson = JsonSerializer.Serialize(studentIds);
            List<Student> students = await studentRepository.GetStudentsByIds(companyId, idsJson);

            List<QrCodeRequestItem> items = [];
            foreach (Student student in students)
            {
                items.Add(new QrCodeRequestItem
                {
                    Value = student.Id.ToString(),
                    Description = $"{student.Name} {student.LastName}".Trim()
                });
            }

            return qrCodeService.GenerateQrCodes(items, size);
        }

        public async Task<PagedResult<Student>> GetStudents(
            int companyId,
            bool? isActive,
            string? identityDocument,
            string? search,
            PersonSearchField? searchBy,
            int? routeId,
            int? gradeId,
            int page,
            int pageSize
        )
        {
            return await studentRepository.GetStudents(companyId, isActive, identityDocument, search, searchBy, routeId, gradeId, page, pageSize);
        }

        public async Task<int> InsertStudent(int companyId, Student student)
        {
            if (await IsRouteInactive(companyId, student.RouteId))
            {
                throw new InactiveRouteException();
            }

            return await studentRepository.InsertStudent(companyId, student);
        }

        public async Task<bool> UpdateStudent(int companyId, int id, Student student)
        {
            // A student already on the route can stay on it after it is deactivated.
            if (await IsRouteInactive(companyId, student.RouteId))
            {
                Student? current = await studentRepository.GetStudent(companyId, id);
                if (current != null && current.RouteId != student.RouteId)
                {
                    throw new InactiveRouteException();
                }
            }

            int affected = await studentRepository.UpdateStudent(companyId, id, student);
            return affected > 0;
        }

        public async Task<bool> DeleteStudent(int companyId, int id)
        {
            int affected = await studentRepository.DeleteStudent(companyId, id);
            return affected > 0;
        }

        private async Task<bool> IsRouteInactive(int companyId, int routeId)
        {
            return await routeRepository.GetRoute(companyId, routeId) is { IsActive: false };
        }
    }
}