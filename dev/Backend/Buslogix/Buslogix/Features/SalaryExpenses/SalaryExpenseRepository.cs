using System.Data;

namespace Buslogix.Features.SalaryExpenses
{
    public class SalaryExpenseRepository(IDataAccess dataAccess) : ISalaryExpenseRepository
    {

        public async Task<SalaryExpense?> GetSalaryExpense(int companyId, long id)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id
            };

            List<SalaryExpense> rows = await dataAccess.ExecuteReader("get_salary_expense", CommandType.StoredProcedure,
                static reader => new SalaryExpense
                {
                    Id = reader.GetInt64OrDefault(0),
                    Date = reader.GetDateTimeOrDefault(1),
                    Amount = reader.GetDecimalOrDefault(2),
                    Description = reader.GetStringOrDefault(3),
                    EmployeeId = reader.GetInt32OrDefault(4)
                }, parameters);

            return rows.Count > 0 ? rows[0] : null;
        }

        public async Task<PagedResult<SalaryExpense>> GetSalaryExpenses(
            int companyId,
            DateTime? date,
            int? employeeId,
            int page,
            int pageSize
        )
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_date"] = date,
                ["p_employee_id"] = employeeId,
                ["p_page"] = page,
                ["p_page_size"] = pageSize
            };

            (List<SalaryExpense> items, long totalCount) = await dataAccess.ExecuteReaderPaged("get_salary_expenses", CommandType.StoredProcedure,
                static reader => new SalaryExpense
                {
                    Id = reader.GetInt64OrDefault(0),
                    Date = reader.GetDateTimeOrDefault(1),
                    Amount = reader.GetDecimalOrDefault(2),
                    Description = reader.GetStringOrDefault(3)
                }, parameters);

            return new PagedResult<SalaryExpense>
            {
                Items = items,
                TotalCount = totalCount,
                Page = page,
                PageSize = pageSize
            };
        }

        public async Task<long> InsertSalaryExpense(int companyId, SalaryExpense expense)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_date"] = expense.Date,
                ["p_amount"] = expense.Amount,
                ["p_description"] = expense.Description,
                ["p_employee_id"] = expense.EmployeeId
            };

            object? result = await dataAccess.ExecuteScalar("insert_salary_expense", CommandType.StoredProcedure, parameters);
            return result != null ? Convert.ToInt64(result) : 0L;
        }

        public async Task<int> UpdateSalaryExpense(int companyId, long id, SalaryExpense expense)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id,
                ["p_date"] = expense.Date,
                ["p_amount"] = expense.Amount,
                ["p_description"] = expense.Description,
                ["p_employee_id"] = expense.EmployeeId
            };

            // The procedure ends with COMMIT, so it returns its affected-row count with a SELECT.
            object? result = await dataAccess.ExecuteScalar("update_salary_expense", CommandType.StoredProcedure, parameters);
            return result != null ? Convert.ToInt32(result) : 0;
        }

        public async Task<int> DeleteSalaryExpense(int companyId, long id)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id
            };

            return await dataAccess.ExecuteNonQuery("delete_salary_expense", CommandType.StoredProcedure, parameters);
        }
    }
}