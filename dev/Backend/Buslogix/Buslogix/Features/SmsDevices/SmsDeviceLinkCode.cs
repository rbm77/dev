namespace Buslogix.Features.SmsDevices
{
    public class SmsDeviceLinkCode
    {
        public int Id { get; set; }
        public string? LinkCode { get; set; }
        public int ExpiresInSeconds { get; set; }
        public string? ApiUrl { get; set; }
        public string? QrCodeBase64 { get; set; }

        public SmsDeviceLinkCode() { }
    }
}
