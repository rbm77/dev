using System.Data;
using MySqlConnector;

namespace Buslogix.Features.SmsDevices
{
    public class SmsDeviceRepository(IDataAccess dataAccess) : ISmsDeviceRepository
    {
        public async Task<PagedResult<SmsDeviceSummary>> GetSmsDevices(int companyId, bool? isEnabled, int page, int pageSize)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_is_enabled"] = isEnabled,
                ["p_page"] = page,
                ["p_page_size"] = pageSize
            };

            (List<SmsDeviceSummary> items, long totalCount) = await dataAccess.ExecuteReaderPaged("get_sms_devices", CommandType.StoredProcedure,
                static reader => new SmsDeviceSummary
                {
                    Id = reader.GetInt32OrDefault(0),
                    Description = reader.GetStringOrDefault(1),
                    IsLinked = reader.GetBooleanOrDefault(2),
                    IsEnabled = reader.GetBooleanOrDefault(3),
                    LastSmsAt = reader.GetDateTimeOrDefault(4)
                }, parameters);

            return new PagedResult<SmsDeviceSummary>
            {
                Items = items,
                TotalCount = totalCount,
                Page = page,
                PageSize = pageSize
            };
        }

        public async Task<SmsDevice?> GetSmsDeviceByCredentials(int id, string token)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_id"] = id,
                ["p_token"] = token
            };

            List<SmsDevice> rows = await dataAccess.ExecuteReader("get_sms_device_by_credentials", CommandType.StoredProcedure,
                reader => new SmsDevice
                {
                    CompanyId = reader.GetInt32OrDefault(0),
                    Id = id,
                    IsEnabled = reader.GetBooleanOrDefault(1)
                }, parameters);

            return rows.FirstOrDefault();
        }

        public async Task<SmsDeviceLinkCode?> InsertSmsDevice(int companyId, SmsDevice smsDevice, string randomDigits)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_description"] = smsDevice.Description,
                ["p_random_digits"] = randomDigits
            };

            try
            {
                List<SmsDeviceLinkCode> rows = await dataAccess.ExecuteReader("insert_sms_device", CommandType.StoredProcedure,
                    static reader => new SmsDeviceLinkCode
                    {
                        Id = reader.GetInt32OrDefault(0),
                        LinkCode = reader.GetStringOrDefault(1),
                        ExpiresInSeconds = reader.GetInt32OrDefault(2)
                    }, parameters);

                return rows.FirstOrDefault();
            }
            catch (MySqlException ex) when (LinkCodeInUseException.IsCauseOf(ex))
            {
                throw new LinkCodeInUseException(ex);
            }
        }

        public async Task<SmsDeviceLinkCode?> RenewLinkCode(int companyId, int id, string randomDigits)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id,
                ["p_random_digits"] = randomDigits
            };

            try
            {
                List<SmsDeviceLinkCode> rows = await dataAccess.ExecuteReader("renew_sms_device_link_code", CommandType.StoredProcedure,
                    reader => new SmsDeviceLinkCode
                    {
                        Id = id,
                        LinkCode = reader.GetStringOrDefault(0),
                        ExpiresInSeconds = reader.GetInt32OrDefault(1)
                    }, parameters);

                return rows.FirstOrDefault();
            }
            catch (MySqlException ex) when (LinkCodeInUseException.IsCauseOf(ex))
            {
                throw new LinkCodeInUseException(ex);
            }
        }

        public async Task<LinkedSmsDevice?> LinkSmsDevice(string linkCode, string token)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_link_code"] = linkCode,
                ["p_token"] = token
            };

            List<LinkedSmsDevice> rows = await dataAccess.ExecuteReader("link_sms_device", CommandType.StoredProcedure,
                static reader => new LinkedSmsDevice
                {
                    SmsDeviceId = reader.GetInt32OrDefault(0),
                    CompanyId = reader.GetInt32OrDefault(1),
                    Token = reader.GetStringOrDefault(2),
                    IsEnabled = reader.GetBooleanOrDefault(3)
                }, parameters);

            return rows.FirstOrDefault();
        }

        public async Task<int> UpdateSmsDevice(int companyId, int id, SmsDevice smsDevice)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id,
                ["p_description"] = smsDevice.Description,
                ["p_is_enabled"] = smsDevice.IsEnabled
            };

            return await dataAccess.ExecuteNonQuery("update_sms_device", CommandType.StoredProcedure, parameters);
        }

        public async Task<int> UpdateLastSms(int id)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_id"] = id
            };

            return await dataAccess.ExecuteNonQuery("update_sms_device_last_sms", CommandType.StoredProcedure, parameters);
        }

        public async Task<int> DeleteSmsDevice(int companyId, int id)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id
            };

            return await dataAccess.ExecuteNonQuery("delete_sms_device", CommandType.StoredProcedure, parameters);
        }
    }
}
