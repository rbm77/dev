
namespace Buslogix.Features.SmsDevices
{
    public interface ISmsDeviceService
    {

        Task<PagedResult<SmsDeviceSummary>> GetSmsDevices(int companyId, bool? isEnabled, int page, int pageSize);

        Task<SmsDeviceLinkCode?> InsertSmsDevice(int companyId, SmsDevice smsDevice);

        Task<SmsDeviceLinkCode?> RenewLinkCode(int companyId, int id);

        Task<LinkedSmsDevice?> LinkSmsDevice(string linkCode);

        Task<bool> UpdateSmsDevice(int companyId, int id, SmsDevice smsDevice);

        Task<bool> DeleteSmsDevice(int companyId, int id);
    }
}
