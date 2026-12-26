using MySqlConnector;

namespace Buslogix.Features.Roles
{
    /// <summary>The role is still assigned to users, so it cannot be deleted. Nothing was deleted.</summary>
    public class RoleInUseException(Exception innerException)
        : Exception("The role is assigned to users.", innerException)
    {
        public static bool IsCauseOf(MySqlException ex)
        {
            return ex.ErrorCode == MySqlErrorCode.RowIsReferenced2
                && ex.Message.Contains("`fk_user_role`", StringComparison.Ordinal);
        }
    }
}
