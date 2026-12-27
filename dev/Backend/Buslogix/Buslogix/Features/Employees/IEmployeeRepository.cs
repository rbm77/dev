using static Buslogix.Common.Shared.Enums;

namespace Buslogix.Features.Employees
{
    public interface IEmployeeRepository
    {
        Task<Employee?> GetEmployee(int companyId, int id);

        Task<PagedResult<Employee>> GetEmployees(
            int companyId,
            bool? isActive = null,
            string? search = null,
            PersonSearchField? searchBy = null,
            int page = 1,
            int pageSize = 20
        );

        Task<int> InsertEmployee(int companyId, Employee employee);

        Task<int> UpdateEmployee(int companyId, int id, Employee employee);

        Task<int> DeleteEmployee(int companyId, int id);
    }
}