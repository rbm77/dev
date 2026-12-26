
namespace Buslogix.Features.MaintenanceExpenses
{
    public interface IMaintenanceExpenseRepository
    {
        Task<MaintenanceExpense?> GetMaintenanceExpense(int companyId, long id);

        Task<PagedResult<MaintenanceExpense>> GetMaintenanceExpenses(
            int companyId,
            DateTime? date = null,
            int? maintenanceId = null,
            int page = 1,
            int pageSize = 20
        );

        Task<long> InsertMaintenanceExpense(int companyId, MaintenanceExpense expense);

        Task<int> UpdateMaintenanceExpense(int companyId, long id, MaintenanceExpense expense);

        Task<int> DeleteMaintenanceExpense(int companyId, long id);
    }
}