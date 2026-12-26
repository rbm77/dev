using MySqlConnector;

namespace Buslogix.Common.Shared
{
    /// <summary>The identity document already belongs to another person (employee or user) or another student of the same company. Nothing was saved.</summary>
    public class IdentityDocumentInUseException(Exception innerException)
        : Exception("The identity document is already registered.", innerException)
    {
        /// <summary>
        /// True when the database rejected the document: either the unique key of personal_data (another person of the company has it), or the
        /// primary key of employee or user (creating reuses the person with that document, who is already an employee or a user), or the unique
        /// key of student (another student of the company has it).
        /// </summary>
        public static bool IsCauseOf(MySqlException ex)
        {
            return ex.ErrorCode == MySqlErrorCode.DuplicateKeyEntry
                && (ex.Message.EndsWith("for key 'personal_data.uq_personal_data_identity_document'", StringComparison.Ordinal)
                    || ex.Message.EndsWith("for key 'employee.PRIMARY'", StringComparison.Ordinal)
                    || ex.Message.EndsWith("for key 'user.PRIMARY'", StringComparison.Ordinal)
                    || ex.Message.EndsWith("for key 'student.uq_student_identity_document'", StringComparison.Ordinal));
        }
    }
}
