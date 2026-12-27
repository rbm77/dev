namespace Buslogix.Features.Salaries
{
    public class Salary
    {
        public int Id { get; set; }
        [Money]
        public decimal Amount { get; set; }
        public DateTime? StartDate { get; set; }

        public Salary() { }
    }
}
