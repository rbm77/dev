using MySqlConnector;

namespace Buslogix.Features.Users
{
    /// <summary>The username already belongs to another user, in this or another company. Nothing was saved.</summary>
    public class UsernameInUseException(Exception innerException)
        : Exception("The username is already registered.", innerException)
    {
        public static bool IsCauseOf(MySqlException ex)
        {
            return ex.ErrorCode == MySqlErrorCode.DuplicateKeyEntry
                && ex.Message.EndsWith("for key 'user.username'", StringComparison.Ordinal);
        }
    }
}
