using System.Data;
using MySqlConnector;

namespace Buslogix.Features.Employees
{
    public class EmployeeRepository(IDataAccess dataAccess) : IEmployeeRepository
    {

        public async Task<Employee?> GetEmployee(int companyId, int id)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id
            };

            List<Employee> rows = await dataAccess.ExecuteReader("get_employee", CommandType.StoredProcedure,
                static reader =>
                {
                    Employee employee = new()
                    {
                        Id = reader.GetInt32OrDefault(0),
                        HireDate = reader.GetDateTimeOrDefault(1),
                        IsActive = reader.GetBooleanOrDefault(2),
                        IdentityDocument = reader.GetStringOrDefault(3),
                        Name = reader.GetStringOrDefault(4),
                        LastName = reader.GetStringOrDefault(5),
                        Address = reader.GetStringOrDefault(6),
                        PhoneNumber = reader.GetStringOrDefault(7),
                        Email = reader.GetStringOrDefault(8)
                    };

                    string? licenseNumber = reader.GetStringOrDefault(9);
                    DateTime? licenseExpiry = reader.GetDateTimeOrDefault(10);
                    if (!string.IsNullOrWhiteSpace(licenseNumber))
                    {
                        employee.DriverDetails = new Driver
                        {
                            LicenseNumber = licenseNumber,
                            LicenseExpiryDate = licenseExpiry
                        };
                    }

                    return employee;
                }, parameters);

            return rows.Count > 0 ? rows[0] : null;
        }

        public async Task<PagedResult<Employee>> GetEmployees(
            int companyId,
            bool? isActive = null,
            string? identityDocument = null,
            string? name = null,
            string? lastName = null,
            int page = 1,
            int pageSize = 20
        )
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_is_active"] = isActive,
                ["p_identity_document"] = identityDocument,
                ["p_name"] = name,
                ["p_lastname"] = lastName,
                ["p_page"] = page,
                ["p_page_size"] = pageSize
            };

            (List<Employee> items, long totalCount) = await dataAccess.ExecuteReaderPaged("get_employees", CommandType.StoredProcedure,
                static reader =>
                {
                    Employee employee = new()
                    {
                        Id = reader.GetInt32OrDefault(0),
                        HireDate = reader.GetDateTimeOrDefault(1),
                        IsActive = reader.GetBooleanOrDefault(2),
                        IdentityDocument = reader.GetStringOrDefault(3),
                        Name = reader.GetStringOrDefault(4),
                        LastName = reader.GetStringOrDefault(5)
                    };

                    string? licenseNumber = reader.GetStringOrDefault(6);
                    if (!string.IsNullOrWhiteSpace(licenseNumber))
                    {
                        employee.DriverDetails = new Driver
                        {
                            LicenseNumber = licenseNumber
                        };
                    }

                    return employee;
                }, parameters);

            return new PagedResult<Employee>
            {
                Items = items,
                TotalCount = totalCount,
                Page = page,
                PageSize = pageSize
            };
        }

        public async Task<int> InsertEmployee(int companyId, Employee employee)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_hire_date"] = employee.HireDate,
                ["p_is_active"] = employee.IsActive,
                ["p_identity_document"] = employee.IdentityDocument,
                ["p_name"] = employee.Name,
                ["p_lastname"] = employee.LastName,
                ["p_address"] = employee.Address,
                ["p_phone_number"] = employee.PhoneNumber,
                ["p_email"] = employee.Email,
                ["p_license_number"] = employee.DriverDetails?.LicenseNumber,
                ["p_license_expiry_date"] = employee.DriverDetails?.LicenseExpiryDate
            };

            try
            {
                object? result = await dataAccess.ExecuteScalar("insert_employee", CommandType.StoredProcedure, parameters);
                return result != null ? (int)result : 0;
            }
            catch (MySqlException ex) when (IdentityDocumentInUseException.IsCauseOf(ex))
            {
                throw new IdentityDocumentInUseException(ex);
            }
        }

        public async Task<int> UpdateEmployee(int companyId, int id, Employee employee)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id,
                ["p_hire_date"] = employee.HireDate,
                ["p_is_active"] = employee.IsActive,
                ["p_identity_document"] = employee.IdentityDocument,
                ["p_name"] = employee.Name,
                ["p_lastname"] = employee.LastName,
                ["p_address"] = employee.Address,
                ["p_phone_number"] = employee.PhoneNumber,
                ["p_email"] = employee.Email,
                ["p_license_number"] = employee.DriverDetails?.LicenseNumber,
                ["p_license_expiry_date"] = employee.DriverDetails?.LicenseExpiryDate
            };

            // The procedure ends with COMMIT, so it returns its affected-row count with a SELECT.
            try
            {
                object? result = await dataAccess.ExecuteScalar("update_employee", CommandType.StoredProcedure, parameters);
                return result != null ? Convert.ToInt32(result) : 0;
            }
            catch (MySqlException ex) when (IdentityDocumentInUseException.IsCauseOf(ex))
            {
                throw new IdentityDocumentInUseException(ex);
            }
            catch (MySqlException ex) when (DriverInUseException.IsCauseOf(ex))
            {
                throw new DriverInUseException(ex);
            }
        }

        public async Task<int> DeleteEmployee(int companyId, int id)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id
            };

            // The procedure ends with COMMIT, so it returns its affected-row count with a SELECT.
            object? result = await dataAccess.ExecuteScalar("delete_employee", CommandType.StoredProcedure, parameters);
            return result != null ? Convert.ToInt32(result) : 0;
        }
    }
}
