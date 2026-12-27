using MySqlConnector;

namespace Buslogix.Features.Employees
{
    /// <summary>The driver has incidents, fuel expenses or custom transports, so the employee cannot stop being a driver. Nothing was saved.</summary>
    public class DriverInUseException(Exception innerException)
        : Exception("The driver has associated records.", innerException)
    {
        public static bool IsCauseOf(MySqlException ex)
        {
            return ex.ErrorCode == MySqlErrorCode.RowIsReferenced2
                && ex.Message.Contains("REFERENCES `driver`", StringComparison.Ordinal);
        }
    }
}
