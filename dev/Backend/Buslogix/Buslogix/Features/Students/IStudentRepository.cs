using static Buslogix.Common.Shared.Enums;

namespace Buslogix.Features.Students
{
    public interface IStudentRepository
    {

        Task<Student?> GetStudent(int companyId, int id);

        Task<List<Student>> GetStudentsByIds(int companyId, string idsJson);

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

        Task<int> UpdateStudent(int companyId, int id, Student student);

        Task<int> DeleteStudent(int companyId, int id);
    }
}