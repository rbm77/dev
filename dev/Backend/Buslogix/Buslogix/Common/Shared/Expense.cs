using System.ComponentModel.DataAnnotations;

namespace Buslogix.Common.Shared
{
    public class Expense
    {
        public long Id { get; set; }
        [Required]
        public DateTime? Date { get; set; }
        [Money]
        public decimal Amount { get; set; }
        [StringLength(130)]
        public string? Description { get; set; }

        public Expense() { }
    }
}
