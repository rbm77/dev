namespace Buslogix.Features.PaymentRequests
{
    public class AutoApprovalResult
    {
        public int ProcessedCount { get; set; }
        public int ApprovedCount { get; set; }
        public int FailedCount { get; set; }
        public List<AutoApprovalFailure> Failures { get; set; } = [];

        public AutoApprovalResult() { }
    }

    // Error is null when the database raised no error but the request was no longer validated at its turn.
    public record AutoApprovalFailure(int CompanyId, int RequestId, bool IsPending, string? Error);
}
