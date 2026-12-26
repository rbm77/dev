using MySqlConnector;

namespace Buslogix.Common.Shared
{
    /// <summary>The identity document already belongs to another person, employee or user, in this or any other company. Nothing was saved.</summary>
    public class IdentityDocumentInUseException(Exception innerException)
        : Exception("The identity document is already registered.", innerException)
    {
        /// <summary>
        /// True when the database rejected the document: either the unique key of personal_data (another person has it, in any company), or the
        /// primary key of employee or user (creating reuses the person with that document, who is already an employee or a user).
        /// </summary>
        public static bool IsCauseOf(MySqlException ex)
        {
            return ex.ErrorCode == MySqlErrorCode.DuplicateKeyEntry
                && (ex.Message.EndsWith("for key 'personal_data.uq_personal_data_identity_document'", StringComparison.Ordinal)
                    || ex.Message.EndsWith("for key 'employee.PRIMARY'", StringComparison.Ordinal)
                    || ex.Message.EndsWith("for key 'user.PRIMARY'", StringComparison.Ordinal));
        }
    }
}
