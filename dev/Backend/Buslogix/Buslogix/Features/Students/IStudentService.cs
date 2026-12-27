using static Buslogix.Common.Shared.Enums;

namespace Buslogix.Features.Students
{
    public interface IStudentService
    {

        Task<Student?> GetStudent(int companyId, int id);

        Task<List<QrCodeResponseItem>> GenerateStudentQrCodes(int companyId, List<int> studentIds, int size);

        Task<PagedResult<Student>> GetStudents(
            int companyId,
            bool? isActive,
            string? identityDocument,
            string? search,
            PersonSearchField? searchBy,
            int? routeId,
            int? gradeId,
            int page,
            int pageSize
        );

        Task<int> InsertStudent(int companyId, Student student);

        Task<bool> UpdateStudent(int companyId, int id, Student student);

        Task<bool> DeleteStudent(int companyId, int id);
    }
}
