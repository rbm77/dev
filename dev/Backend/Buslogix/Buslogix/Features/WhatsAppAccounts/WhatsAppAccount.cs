using System.ComponentModel.DataAnnotations;

namespace Buslogix.Features.WhatsAppAccounts
{
    public class WhatsAppAccount
    {
        public int CompanyId { get; set; }
        public int Id { get; set; }
        [Required]
        [StringLength(32)]
        [RegularExpression("[0-9]+")]
        public string? PhoneNumberId { get; set; }
        [Required]
        [StringLength(512)]
        public string? AccessToken { get; set; }
        public bool IsActive { get; set; }

        public WhatsAppAccount() { }
    }
}
