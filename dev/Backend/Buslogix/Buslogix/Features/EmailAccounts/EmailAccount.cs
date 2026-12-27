using System.ComponentModel.DataAnnotations;

namespace Buslogix.Features.EmailAccounts
{
    public class EmailAccount
    {
        public int CompanyId { get; set; }
        public int Id { get; set; }
        [Required]
        [StringLength(50)]
        [EmailFormat]
        public string? EmailAddress { get; set; }
        [Required]
        [StringLength(30)]
        public string? AppPassword { get; set; }
        [Required]
        [StringLength(50)]
        public string? ImapHost { get; set; }
        [Range(1, 65535)]
        public int ImapPort { get; set; }
        public bool IsActive { get; set; }
        public DateTime? LastCheckedAt { get; set; }

        public EmailAccount() { }
    }
}
