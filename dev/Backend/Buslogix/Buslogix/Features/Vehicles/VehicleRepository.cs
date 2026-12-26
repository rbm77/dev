using System.Data;
using MySqlConnector;

namespace Buslogix.Features.Vehicles
{
    public class VehicleRepository(IDataAccess dataAccess) : IVehicleRepository
    {

        public async Task<Vehicle?> GetVehicle(int companyId, int id)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id
            };

            List<Vehicle> rows = await dataAccess.ExecuteReader("get_vehicle", CommandType.StoredProcedure,
                static reader => new Vehicle
                {
                    Id = reader.GetInt32OrDefault(0),
                    LicensePlate = reader.GetStringOrDefault(1),
                    Make = reader.GetStringOrDefault(2),
                    Model = reader.GetStringOrDefault(3),
                    ManufactureYear = reader.GetInt32OrDefault(4),
                    Capacity = reader.GetInt32OrDefault(5),
                    Mileage = reader.GetInt32OrDefault(6),
                    AcquisitionDate = reader.GetDateTimeOrDefault(7),
                    IsActive = reader.GetBooleanOrDefault(8)
                }, parameters);

            return rows.Count > 0 ? rows[0] : null;
        }

        public async Task<PagedResult<Vehicle>> GetVehicles(
            int companyId,
            bool? isActive,
            string? licensePlate,
            string? make,
            string? model,
            int page,
            int pageSize
        )
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_is_active"] = isActive,
                ["p_license_plate"] = licensePlate,
                ["p_make"] = make,
                ["p_model"] = model,
                ["p_page"] = page,
                ["p_page_size"] = pageSize
            };

            (List<Vehicle> items, long totalCount) = await dataAccess.ExecuteReaderPaged("get_vehicles", CommandType.StoredProcedure,
                static reader => new Vehicle
                {
                    Id = reader.GetInt32OrDefault(0),
                    LicensePlate = reader.GetStringOrDefault(1),
                    Make = reader.GetStringOrDefault(2),
                    Model = reader.GetStringOrDefault(3),
                    IsActive = reader.GetBooleanOrDefault(4)
                }, parameters);

            return new PagedResult<Vehicle>
            {
                Items = items,
                TotalCount = totalCount,
                Page = page,
                PageSize = pageSize
            };
        }

        public async Task<int> InsertVehicle(int companyId, Vehicle vehicle)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_license_plate"] = vehicle.LicensePlate,
                ["p_make"] = vehicle.Make,
                ["p_model"] = vehicle.Model,
                ["p_manufacture_year"] = vehicle.ManufactureYear,
                ["p_capacity"] = vehicle.Capacity,
                ["p_mileage"] = vehicle.Mileage,
                ["p_acquisition_date"] = vehicle.AcquisitionDate,
                ["p_is_active"] = vehicle.IsActive
            };

            try
            {
                object? result = await dataAccess.ExecuteScalar("insert_vehicle", CommandType.StoredProcedure, parameters);
                return result != null ? (int)result : 0;
            }
            catch (MySqlException ex) when (LicensePlateInUseException.IsCauseOf(ex))
            {
                throw new LicensePlateInUseException(ex);
            }
        }

        public async Task<int> UpdateVehicle(int companyId, int id, Vehicle vehicle)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id,
                ["p_license_plate"] = vehicle.LicensePlate,
                ["p_make"] = vehicle.Make,
                ["p_model"] = vehicle.Model,
                ["p_manufacture_year"] = vehicle.ManufactureYear,
                ["p_capacity"] = vehicle.Capacity,
                ["p_mileage"] = vehicle.Mileage,
                ["p_acquisition_date"] = vehicle.AcquisitionDate,
                ["p_is_active"] = vehicle.IsActive
            };

            try
            {
                return await dataAccess.ExecuteNonQuery("update_vehicle", CommandType.StoredProcedure, parameters);
            }
            catch (MySqlException ex) when (LicensePlateInUseException.IsCauseOf(ex))
            {
                throw new LicensePlateInUseException(ex);
            }
        }

        public async Task<int> DeleteVehicle(int companyId, int id)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id
            };

            return await dataAccess.ExecuteNonQuery("delete_vehicle", CommandType.StoredProcedure, parameters);
        }
    }
}