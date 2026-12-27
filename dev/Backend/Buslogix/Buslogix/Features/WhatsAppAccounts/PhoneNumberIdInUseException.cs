using MySqlConnector;

namespace Buslogix.Features.WhatsAppAccounts
{
    /// <summary>The phone number id already belongs to another account, in this or another company. Nothing was saved.</summary>
    public class PhoneNumberIdInUseException(Exception innerException)
        : Exception("The phone number id is already registered.", innerException)
    {
        public static bool IsCauseOf(MySqlException ex)
        {
            return ex.ErrorCode == MySqlErrorCode.DuplicateKeyEntry
                && ex.Message.EndsWith("for key 'whatsapp_account.uq_whatsapp_account_phone_number_id'", StringComparison.Ordinal);
        }
    }
}
