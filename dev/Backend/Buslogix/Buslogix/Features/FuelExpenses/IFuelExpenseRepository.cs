
namespace Buslogix.Features.FuelExpenses
{
    public interface IFuelExpenseRepository
    {
        Task<FuelExpense?> GetFuelExpense(int companyId, long id);

        Task<PagedResult<FuelExpense>> GetFuelExpenses(
            int companyId,
            DateTime? date = null,
            int? vehicleId = null,
            int? driverId = null,
            int page = 1,
            int pageSize = 20
        );

        Task<long> InsertFuelExpense(int companyId, FuelExpense expense);

        Task<int> UpdateFuelExpense(int companyId, long id, FuelExpense expense);

        Task<int> DeleteFuelExpense(int companyId, long id);
    }
}