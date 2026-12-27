using System.Data;

namespace Buslogix.Features.CustomTransports
{
    public class CustomTransportRepository(IDataAccess dataAccess) : ICustomTransportRepository
    {

        public async Task<CustomTransport?> GetCustomTransport(int companyId, int id)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id
            };

            List<CustomTransport> rows = await dataAccess.ExecuteReader("get_custom_transport", CommandType.StoredProcedure,
                static reader => new CustomTransport
                {
                    Id = reader.GetInt32OrDefault(0),
                    VehicleId = reader.GetInt32OrDefault(1),
                    DriverId = reader.GetInt32OrDefault(2),
                    Amount = reader.GetDecimalOrDefault(3),
                    Description = reader.GetStringOrDefault(4),
                    ScheduledDate = reader.GetDateTimeOrDefault(5),
                    CompletedDate = reader.GetDateTimeOrDefault(6)
                }, parameters);

            return rows.Count > 0 ? rows[0] : null;
        }

        public async Task<PagedResult<CustomTransport>> GetPendingCustomTransports(
            int companyId,
            int? vehicleId = null,
            int? driverId = null,
            int page = 1,
            int pageSize = 20
        )
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_vehicle_id"] = vehicleId,
                ["p_driver_id"] = driverId,
                ["p_page"] = page,
                ["p_page_size"] = pageSize
            };

            (List<CustomTransport> items, long totalCount) = await dataAccess.ExecuteReaderPaged("get_pending_custom_transports", CommandType.StoredProcedure,
                static reader => new CustomTransport
                {
                    Id = reader.GetInt32OrDefault(0),
                    VehicleId = reader.GetInt32OrDefault(1),
                    DriverId = reader.GetInt32OrDefault(2),
                    ScheduledDate = reader.GetDateTimeOrDefault(3),
                    Amount = reader.GetDecimalOrDefault(4)
                }, parameters);

            return new PagedResult<CustomTransport>
            {
                Items = items,
                TotalCount = totalCount,
                Page = page,
                PageSize = pageSize
            };
        }

        public async Task<PagedResult<CustomTransport>> GetCompletedCustomTransports(
            int companyId,
            int? vehicleId = null,
            int? driverId = null,
            int page = 1,
            int pageSize = 20
        )
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_vehicle_id"] = vehicleId,
                ["p_driver_id"] = driverId,
                ["p_page"] = page,
                ["p_page_size"] = pageSize
            };

            (List<CustomTransport> items, long totalCount) = await dataAccess.ExecuteReaderPaged("get_completed_custom_transports", CommandType.StoredProcedure,
                static reader => new CustomTransport
                {
                    Id = reader.GetInt32OrDefault(0),
                    VehicleId = reader.GetInt32OrDefault(1),
                    DriverId = reader.GetInt32OrDefault(2),
                    CompletedDate = reader.GetDateTimeOrDefault(3),
                    Amount = reader.GetDecimalOrDefault(4)
                }, parameters);

            return new PagedResult<CustomTransport>
            {
                Items = items,
                TotalCount = totalCount,
                Page = page,
                PageSize = pageSize
            };
        }

        public async Task<int> InsertCustomTransport(int companyId, CustomTransport customTransport)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_vehicle_id"] = customTransport.VehicleId,
                ["p_driver_id"] = customTransport.DriverId,
                ["p_amount"] = customTransport.Amount,
                ["p_description"] = customTransport.Description,
                ["p_scheduled_date"] = customTransport.ScheduledDate
            };

            object? result = await dataAccess.ExecuteScalar("insert_custom_transport", CommandType.StoredProcedure, parameters);
            return result != null ? (int)result : 0;
        }

        public async Task<int> UpdateCustomTransport(int companyId, int id, CustomTransport customTransport)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id,
                ["p_vehicle_id"] = customTransport.VehicleId,
                ["p_driver_id"] = customTransport.DriverId,
                ["p_amount"] = customTransport.Amount,
                ["p_description"] = customTransport.Description,
                ["p_scheduled_date"] = customTransport.ScheduledDate
            };

            // The procedure ends with COMMIT, so it returns its affected-row count with a SELECT.
            object? result = await dataAccess.ExecuteScalar("update_custom_transport", CommandType.StoredProcedure, parameters);
            return result != null ? Convert.ToInt32(result) : 0;
        }

        public async Task<int> DeleteCustomTransport(int companyId, int id)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id
            };

            // The procedure ends with COMMIT, so it returns its affected-row count with a SELECT.
            object? result = await dataAccess.ExecuteScalar("delete_custom_transport", CommandType.StoredProcedure, parameters);
            return result != null ? Convert.ToInt32(result) : 0;
        }

        public async Task<int> CompleteCustomTransport(int companyId, int id, CustomTransport customTransport)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id,
                ["p_completed_date"] = customTransport.CompletedDate
            };

            // The procedure ends with COMMIT, so it returns its affected-row count with a SELECT.
            object? result = await dataAccess.ExecuteScalar("complete_custom_transport", CommandType.StoredProcedure, parameters);
            return result != null ? Convert.ToInt32(result) : 0;
        }
    }
}