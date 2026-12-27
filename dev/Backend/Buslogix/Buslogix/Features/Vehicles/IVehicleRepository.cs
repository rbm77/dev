using static Buslogix.Common.Shared.Enums;

namespace Buslogix.Features.Vehicles
{
    public interface IVehicleRepository
    {

        Task<Vehicle?> GetVehicle(int companyId, int id);

        Task<PagedResult<Vehicle>> GetVehicles(
            int companyId,
            bool? isActive,
            string? search,
            VehicleSearchField? searchBy,
            int page,
            int pageSize
        );

        Task<int> InsertVehicle(int companyId, Vehicle vehicle);

        Task<int> UpdateVehicle(int companyId, int id, Vehicle vehicle);

        Task<int> DeleteVehicle(int companyId, int id);

    }
}