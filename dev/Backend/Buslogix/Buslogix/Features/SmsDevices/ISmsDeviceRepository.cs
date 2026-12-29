
namespace Buslogix.Features.SmsDevices
{
    public interface ISmsDeviceRepository
    {

        Task<PagedResult<SmsDeviceSummary>> GetSmsDevices(int companyId, bool? isEnabled, int page, int pageSize);

        Task<SmsDevice?> GetSmsDeviceByCredentials(int id, string token);

        Task<SmsDeviceLinkCode?> InsertSmsDevice(int companyId, SmsDevice smsDevice, string randomDigits);

        Task<SmsDeviceLinkCode?> RenewLinkCode(int companyId, int id, string randomDigits);

        Task<LinkedSmsDevice?> LinkSmsDevice(string linkCode, string token);

        Task<int> UpdateSmsDevice(int companyId, int id, SmsDevice smsDevice);

        Task<int> UpdateLastSms(int id);

        Task<int> DeleteSmsDevice(int companyId, int id);
    }
}
