using System.Data;
using System.Text.Json;
using MySqlConnector;

namespace Buslogix.Features.PaymentRequests
{
    public class PaymentRequestRepository(IDataAccess dataAccess) : IPaymentRequestRepository
    {

        public async Task<PaymentRequest?> GetPaymentRequest(int companyId, int id)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id
            };

            List<PaymentRequest> rows = await dataAccess.ExecuteReader("get_payment_request", CommandType.StoredProcedure,
                static reader => new PaymentRequest
                {
                    Id = reader.GetInt32OrDefault(0),
                    Date = reader.GetDateTimeOrDefault(1),
                    Amount = reader.GetDecimalOrDefault(2),
                    StudentId = reader.GetInt32OrDefault(3),
                    ReceiptReference = reader.GetStringOrDefault(4),
                    RequestedAt = reader.GetDateTimeOrDefault(5),
                    IsValidated = reader.GetBooleanOrDefault(6)
                }, parameters);

            return rows.Count > 0 ? rows[0] : null;
        }

        public async Task<PagedResult<PaymentRequest>> GetPaymentRequests(int companyId, DateTime? requestedAt = null, bool? isValidated = null, string? receiptReference = null, int page = 1, int pageSize = 20)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_requested_at"] = requestedAt,
                ["p_is_validated"] = isValidated,
                ["p_receipt_reference"] = receiptReference,
                ["p_page"] = page,
                ["p_page_size"] = pageSize
            };

            (List<PaymentRequest> items, long totalCount) = await dataAccess.ExecuteReaderPaged("get_payment_requests", CommandType.StoredProcedure,
                static reader => new PaymentRequest
                {
                    Id = reader.GetInt32OrDefault(0),
                    Date = reader.GetDateTimeOrDefault(1),
                    Amount = reader.GetDecimalOrDefault(2),
                    StudentId = reader.GetInt32OrDefault(3),
                    ReceiptReference = reader.GetStringOrDefault(4),
                    RequestedAt = reader.GetDateTimeOrDefault(5),
                    IsValidated = reader.GetBooleanOrDefault(6)
                }, parameters);

            return new PagedResult<PaymentRequest>
            {
                Items = items,
                TotalCount = totalCount,
                Page = page,
                PageSize = pageSize
            };
        }

        public async Task<int> InsertPaymentRequest(int companyId, PaymentRequest paymentRequest)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_date"] = paymentRequest.Date,
                ["p_amount"] = paymentRequest.Amount,
                ["p_student_id"] = paymentRequest.StudentId,
                ["p_receipt_reference"] = string.IsNullOrWhiteSpace(paymentRequest.ReceiptReference) ? null : paymentRequest.ReceiptReference.Trim()
            };

            object? result = await dataAccess.ExecuteScalar("insert_payment_request", CommandType.StoredProcedure, parameters);
            return result != null ? (int)result : 0;
        }

        public async Task<long> ApprovePaymentRequest(int companyId, int id)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id
            };

            Dictionary<string, DbType> outputParameters = new()
            {
                ["p_new_payment_id"] = DbType.Int64
            };

            try
            {
                (_, IDictionary<string, object?> output) = await dataAccess.ExecuteNonQuery("approve_payment_request", CommandType.StoredProcedure, parameters, outputParameters);
                return Convert.ToInt64(output["p_new_payment_id"] ?? 0L);
            }
            catch (MySqlException ex) when (ex.ErrorCode == MySqlErrorCode.DuplicateKeyEntry && ex.Message.Contains("payment_receipt_reference"))
            {
                throw new ReceiptReferenceInUseException(ex);
            }
        }

        public async Task<AutoApprovalResult> AutoApprovePaymentRequests()
        {
            List<AutoApprovalResult> rows = await dataAccess.ExecuteReader("auto_approve_payment_requests", CommandType.StoredProcedure,
                static reader => new AutoApprovalResult
                {
                    ProcessedCount = reader.GetInt32OrDefault(0),
                    ApprovedCount = reader.GetInt32OrDefault(1),
                    FailedCount = reader.GetInt32OrDefault(2),
                    Failures = JsonSerializer.Deserialize<List<AutoApprovalFailure>>(reader.GetString(3), JsonSerializerOptions.Web) ?? []
                }, null);

            return rows.Count > 0 ? rows[0] : new AutoApprovalResult();
        }

        public async Task<bool> RejectPaymentRequest(int companyId, int id)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id
            };

            int affected = await dataAccess.ExecuteNonQuery("reject_payment_request", CommandType.StoredProcedure, parameters);
            return affected > 0;
        }

        public async Task<PaymentRequestValidationResult> ValidatePaymentRequest(int companyId, int id)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id
            };

            // The procedure returns the rows it validated: with auto-approval the nested CALL ends in COMMIT,
            // so the affected-rows count of ExecuteNonQuery would be 0 even when it succeeded.
            List<PaymentRequestValidationResult> rows = await dataAccess.ExecuteReader("validate_payment_request", CommandType.StoredProcedure,
                static reader => new PaymentRequestValidationResult(
                    Found: reader.GetInt32OrDefault(0) > 0,
                    ReferenceInUse: reader.GetInt32OrDefault(1) > 0,
                    ApprovalError: reader.IsDBNull(2) ? null : reader.GetString(2)), parameters);

            return rows.Count > 0 ? rows[0] : new PaymentRequestValidationResult(false, false, null);
        }
    }
}
