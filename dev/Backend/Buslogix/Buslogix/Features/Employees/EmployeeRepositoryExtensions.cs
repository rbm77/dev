namespace Buslogix.Features.Employees
{
    public static class EmployeeRepositoryExtensions
    {
        /// <summary>409 messages: an inactive employee cannot be assigned to a record. Records that already have it can keep it.</summary>
        public const string InactiveDriverMessage = "The driver is inactive.";
        public const string InactiveEmployeeMessage = "The employee is inactive.";

        /// <summary>Also valid for drivers: a driver's id is its employee id.</summary>
        public static async Task<bool> IsEmployeeInactive(this IEmployeeRepository employeeRepository, int companyId, int? employeeId)
        {
            return employeeId is int id && await employeeRepository.GetEmployee(companyId, id) is { IsActive: false };
        }
    }
}
