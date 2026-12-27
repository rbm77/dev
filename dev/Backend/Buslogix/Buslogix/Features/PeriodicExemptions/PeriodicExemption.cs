namespace Buslogix.Features.PeriodicExemptions
{
    public class PeriodicExemption
    {
        public int Id { get; set; }
        public int StudentId { get; set; }
        public string? Description { get; set; }
        public DateTime? StartDate { get; set; }
        public DateTime? EndDate { get; set; }
        [Percentage]
        public decimal Percentage { get; set; }

        public PeriodicExemption() { }
    }
}
