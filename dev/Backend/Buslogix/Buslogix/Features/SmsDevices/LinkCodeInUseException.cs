using MySqlConnector;

namespace Buslogix.Features.SmsDevices
{
    /// <summary>The generated link code already belongs to another SMS device. Nothing was saved.</summary>
    public class LinkCodeInUseException(Exception innerException)
        : Exception("No se pudo generar el código. Inténtalo de nuevo.", innerException)
    {
        public static bool IsCauseOf(MySqlException ex)
        {
            return ex.ErrorCode == MySqlErrorCode.DuplicateKeyEntry
                && ex.Message.EndsWith("for key 'sms_device.uq_sms_device_link_code'", StringComparison.Ordinal);
        }
    }
}
