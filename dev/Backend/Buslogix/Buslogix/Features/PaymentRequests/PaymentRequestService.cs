using Buslogix.Features.PaymentMatching;
using Buslogix.Features.PaymentMatching.Abstractions;
using static Buslogix.Common.Shared.Enums;

namespace Buslogix.Features.PaymentRequests
{
    public class PaymentRequestService(
        IPaymentRequestRepository paymentRequestRepository,
        IPaymentMatchQueue paymentMatchQueue,
        ILogHandler logHandler) : IPaymentRequestService
    {

        public async Task<PaymentRequest?> GetPaymentRequest(int companyId, int id)
        {
            return await paymentRequestRepository.GetPaymentRequest(companyId, id);
        }

        public async Task<PagedResult<PaymentRequest>> GetPaymentRequests(int companyId, DateTime? requestedAt = null, bool? isValidated = null, string? receiptReference = null, int page = 1, int pageSize = 20)
        {
            return await paymentRequestRepository.GetPaymentRequests(companyId, requestedAt, isValidated, receiptReference, page, pageSize);
        }

        public async Task<int> InsertPaymentRequest(int companyId, PaymentRequest paymentRequest)
        {
            int id = await paymentRequestRepository.InsertPaymentRequest(companyId, paymentRequest);

            if (id > 0 && !string.IsNullOrWhiteSpace(paymentRequest.ReceiptReference))
            {
                await paymentMatchQueue.Enqueue(new PaymentMatchRequest(companyId, paymentRequest.ReceiptReference.Trim()));
            }

            return id;
        }

        public async Task<long> ApprovePaymentRequest(int companyId, int id)
        {
            try
            {
                return await paymentRequestRepository.ApprovePaymentRequest(companyId, id);
            }
            catch (ReceiptReferenceInUseException ex)
            {
                await logHandler.WriteLog(
                    $"Payment approval failed for request {id} of company {companyId} (returned to pending): {ex.InnerException?.Message}",
                    LogType.Warning);
                throw;
            }
        }

        public async Task<bool> RejectPaymentRequest(int companyId, int id)
        {
            return await paymentRequestRepository.RejectPaymentRequest(companyId, id);
        }

        public async Task<PaymentRequestValidationResult> ValidatePaymentRequest(int companyId, int id)
        {
            PaymentRequestValidationResult result = await paymentRequestRepository.ValidatePaymentRequest(companyId, id);

            if (result.ReferenceInUse)
            {
                await logHandler.WriteLog(
                    $"Validation failed for request {id} of company {companyId} (returned to pending): {result.ApprovalError ?? "the receipt reference is already registered in another payment"}",
                    LogType.Warning);
            }
            else if (result.ApprovalError is not null)
            {
                await logHandler.WriteLog(
                    $"Payment auto-approval failed for request {id} of company {companyId} (left validated): {result.ApprovalError}",
                    LogType.Warning);
            }

            return result;
        }

        public async Task<AutoApprovalResult> AutoApprovePaymentRequests()
        {
            AutoApprovalResult result = await paymentRequestRepository.AutoApprovePaymentRequests();

            foreach (AutoApprovalFailure failure in result.Failures)
            {
                string outcome = failure.IsPending ? "returned to pending" : "left validated";
                string cause = failure.Error is null ? ": the request was no longer validated" : $" ({outcome}): {failure.Error}";
                await logHandler.WriteLog(
                    $"Payment auto-approval failed for request {failure.RequestId} of company {failure.CompanyId}{cause}",
                    LogType.Warning);
            }

            return result;
        }
    }
}
