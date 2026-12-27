namespace Buslogix.Features.Vehicles
{
    public static class VehicleRepositoryExtensions
    {
        /// <summary>409 message: an inactive vehicle cannot be assigned to a record. Records that already have it can keep it.</summary>
        public const string InactiveVehicleMessage = "The vehicle is inactive.";

        public static async Task<bool> IsVehicleInactive(this IVehicleRepository vehicleRepository, int companyId, int? vehicleId)
        {
            return vehicleId is int id && await vehicleRepository.GetVehicle(companyId, id) is { IsActive: false };
        }
    }
}
