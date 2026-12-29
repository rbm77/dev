using System.ComponentModel.DataAnnotations;

namespace Buslogix.Features.SmsDevices
{
    public class SmsDevice
    {
        public int CompanyId { get; set; }
        public int Id { get; set; }
        [Required]
        [StringLength(50)]
        public string? Description { get; set; }
        public bool IsEnabled { get; set; }

        public SmsDevice() { }
    }
}
