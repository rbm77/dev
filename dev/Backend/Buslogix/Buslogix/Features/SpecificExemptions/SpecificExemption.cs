namespace Buslogix.Features.SpecificExemptions
{
    public class SpecificExemption
    {
        public int Id { get; set; }
        public int StudentId { get; set; }
        public int PaymentPeriodId { get; set; }
        public string? Description { get; set; }
        [Percentage]
        public decimal Percentage { get; set; }

        public SpecificExemption() { }
    }
}
