using MySqlConnector;

namespace Buslogix.Features.Vehicles
{
    /// <summary>The license plate already belongs to another vehicle of the same company. Nothing was saved.</summary>
    public class LicensePlateInUseException(Exception innerException)
        : Exception("The license plate is already registered.", innerException)
    {
        public static bool IsCauseOf(MySqlException ex)
        {
            return ex.ErrorCode == MySqlErrorCode.DuplicateKeyEntry
                && ex.Message.EndsWith("for key 'vehicle.uq_vehicle_license_plate'", StringComparison.Ordinal);
        }
    }
}
