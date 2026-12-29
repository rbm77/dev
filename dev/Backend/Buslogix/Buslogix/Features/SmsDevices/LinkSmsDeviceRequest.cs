using System.ComponentModel.DataAnnotations;

namespace Buslogix.Features.SmsDevices
{
    public class LinkSmsDeviceRequest
    {
        [Required]
        public string? LinkCode { get; set; }

        public LinkSmsDeviceRequest() { }
    }
}
