using System.ComponentModel.DataAnnotations;

namespace Buslogix.Features.FuelExpenses
{
    public class FuelExpense : Expense
    {
        public int VehicleId { get; set; }
        public int DriverId { get; set; }
        [Range(1, int.MaxValue)]
        public int Liters { get; set; }

        public FuelExpense() { }
    }
}
