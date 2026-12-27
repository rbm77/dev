using System.ComponentModel.DataAnnotations;

namespace Buslogix.Features.Payments
{
    public class Payment
    {
        public long Id { get; set; }
        [Required]
        public DateTime? Date { get; set; }
        [Money]
        public decimal Amount { get; set; }
        public int StudentId { get; set; }
        public string? ReceiptReference { get; set; }

        public Payment() { }
    }
}
