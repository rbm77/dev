using System.ComponentModel.DataAnnotations;

namespace Buslogix.Features.EmailSenders
{
    public class EmailSender
    {
        public int CompanyId { get; set; }
        public int Id { get; set; }
        [Required]
        [StringLength(50)]
        [EmailFormat]
        public string? SenderAddress { get; set; }
        [StringLength(50)]
        public string? Description { get; set; }
        public bool IsActive { get; set; }

        public EmailSender() { }
    }
}
