namespace Buslogix.Features.SmsDevices
{
    public class LinkedSmsDevice
    {
        public int SmsDeviceId { get; set; }
        public int CompanyId { get; set; }
        public string? Token { get; set; }
        public bool IsEnabled { get; set; }

        public LinkedSmsDevice() { }
    }
}
