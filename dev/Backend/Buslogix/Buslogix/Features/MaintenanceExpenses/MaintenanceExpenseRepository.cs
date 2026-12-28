using System.Data;

namespace Buslogix.Features.MaintenanceExpenses
{
    public class MaintenanceExpenseRepository(IDataAccess dataAccess) : IMaintenanceExpenseRepository
    {

        public async Task<MaintenanceExpense?> GetMaintenanceExpense(int companyId, long id)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id
            };

            List<MaintenanceExpense> rows = await dataAccess.ExecuteReader("get_maintenance_expense", CommandType.StoredProcedure,
                static reader => new MaintenanceExpense
                {
                    Id = reader.GetInt64OrDefault(0),
                    Date = reader.GetDateTimeOrDefault(1),
                    Amount = reader.GetDecimalOrDefault(2),
                    Description = reader.GetStringOrDefault(3),
                    MaintenanceId = reader.GetInt32OrDefault(4)
                }, parameters);

            return rows.Count > 0 ? rows[0] : null;
        }

        public async Task<PagedResult<MaintenanceExpense>> GetMaintenanceExpenses(
            int companyId,
            DateTime? date = null,
            int? maintenanceId = null,
            int page = 1,
            int pageSize = 20
        )
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_date"] = date,
                ["p_maintenance_id"] = maintenanceId,
                ["p_page"] = page,
                ["p_page_size"] = pageSize
            };

            (List<MaintenanceExpense> items, long totalCount) = await dataAccess.ExecuteReaderPaged("get_maintenance_expenses", CommandType.StoredProcedure,
                static reader => new MaintenanceExpense
                {
                    Id = reader.GetInt64OrDefault(0),
                    Date = reader.GetDateTimeOrDefault(1),
                    Amount = reader.GetDecimalOrDefault(2),
                    Description = reader.GetStringOrDefault(3)
                }, parameters);

            return new PagedResult<MaintenanceExpense>
            {
                Items = items,
                TotalCount = totalCount,
                Page = page,
                PageSize = pageSize
            };
        }

        public async Task<long> InsertMaintenanceExpense(int companyId, MaintenanceExpense expense)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_date"] = expense.Date,
                ["p_amount"] = expense.Amount,
                ["p_description"] = expense.Description,
                ["p_maintenance_id"] = expense.MaintenanceId
            };

            object? result = await dataAccess.ExecuteScalar("insert_maintenance_expense", CommandType.StoredProcedure, parameters);
            return result != null ? Convert.ToInt64(result) : 0L;
        }

        public async Task<int> UpdateMaintenanceExpense(int companyId, long id, MaintenanceExpense expense)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id,
                ["p_date"] = expense.Date,
                ["p_amount"] = expense.Amount,
                ["p_description"] = expense.Description,
                ["p_maintenance_id"] = expense.MaintenanceId
            };

            // The procedure ends with COMMIT, so it returns its affected-row count with a SELECT.
            object? result = await dataAccess.ExecuteScalar("update_maintenance_expense", CommandType.StoredProcedure, parameters);
            return result != null ? Convert.ToInt32(result) : 0;
        }

        public async Task<int> DeleteMaintenanceExpense(int companyId, long id)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id
            };

            return await dataAccess.ExecuteNonQuery("delete_maintenance_expense", CommandType.StoredProcedure, parameters);
        }
    }
}