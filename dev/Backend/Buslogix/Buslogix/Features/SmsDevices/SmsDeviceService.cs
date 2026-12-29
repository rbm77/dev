using System.Text.Json;

namespace Buslogix.Features.SmsDevices
{
    public class SmsDeviceService(
        ISmsDeviceRepository smsDeviceRepository,
        ISystemConfigurationRepository systemConfigurationRepository,
        IQrCodeService qrCodeService) : ISmsDeviceService
    {
        private const int LinkCodeLength = 10;
        private const int TokenLength = 16;
        private const int MaxLinkCodeAttempts = 5;
        private const int QrCodeSize = 10;

        public async Task<PagedResult<SmsDeviceSummary>> GetSmsDevices(int companyId, bool? isEnabled, int page, int pageSize)
        {
            return await smsDeviceRepository.GetSmsDevices(companyId, isEnabled, page, pageSize);
        }

        public async Task<SmsDeviceLinkCode?> InsertSmsDevice(int companyId, SmsDevice smsDevice)
        {
            return await GenerateLinkCode(randomDigits => smsDeviceRepository.InsertSmsDevice(companyId, smsDevice, randomDigits));
        }

        public async Task<SmsDeviceLinkCode?> RenewLinkCode(int companyId, int id)
        {
            return await GenerateLinkCode(randomDigits => smsDeviceRepository.RenewLinkCode(companyId, id, randomDigits));
        }

        public async Task<LinkedSmsDevice?> LinkSmsDevice(string linkCode)
        {
            if (linkCode.Length != LinkCodeLength || !linkCode.All(char.IsAsciiDigit))
            {
                return null;
            }

            // The database ignores this token when the SMS device already has one.
            return await smsDeviceRepository.LinkSmsDevice(linkCode, RandomGenerator.GenerateRandomString(TokenLength));
        }

        public async Task<bool> UpdateSmsDevice(int companyId, int id, SmsDevice smsDevice)
        {
            int affected = await smsDeviceRepository.UpdateSmsDevice(companyId, id, smsDevice);
            return affected > 0;
        }

        public async Task<bool> DeleteSmsDevice(int companyId, int id)
        {
            int affected = await smsDeviceRepository.DeleteSmsDevice(companyId, id);
            return affected > 0;
        }

        // Saves the link code with the given operation and adds what the phone needs to use it. Null when the SMS device does not exist.
        private async Task<SmsDeviceLinkCode?> GenerateLinkCode(Func<string, Task<SmsDeviceLinkCode?>> saveLinkCode)
        {
            string? apiUrl = (await systemConfigurationRepository.GetSystemConfiguration())?.ApiUrl;
            if (string.IsNullOrWhiteSpace(apiUrl))
            {
                throw new ApiUrlNotConfiguredException();
            }

            SmsDeviceLinkCode? linkCode = await SaveWithRetries(saveLinkCode);
            if (linkCode == null)
            {
                return null;
            }

            string qrCodeValue = JsonSerializer.Serialize(new { url = apiUrl, code = linkCode.LinkCode });
            linkCode.ApiUrl = apiUrl;
            linkCode.QrCodeBase64 = qrCodeService.GenerateQrCodes([new QrCodeRequestItem { Value = qrCodeValue }], QrCodeSize)[0].QrCodeBase64;
            return linkCode;
        }

        // Another SMS device can already have the same code, so it tries again with other digits. The last failure reaches the caller.
        private static async Task<SmsDeviceLinkCode?> SaveWithRetries(Func<string, Task<SmsDeviceLinkCode?>> saveLinkCode)
        {
            for (int attempt = 1; ; attempt++)
            {
                try
                {
                    return await saveLinkCode(RandomGenerator.GenerateRandomDigits(LinkCodeLength));
                }
                catch (LinkCodeInUseException) when (attempt < MaxLinkCodeAttempts)
                {
                }
            }
        }
    }
}
