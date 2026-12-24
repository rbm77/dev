namespace Buslogix.Features.PaymentRequests
{
    /// <param name="Found">The request exists in the company.</param>
    /// <param name="ReferenceInUse">Another payment already has the reference, so the request went back to pending.</param>
    /// <param name="ApprovalError">Why auto-approval could not register the payment; null when it did not fail. For the log only.</param>
    public record PaymentRequestValidationResult(bool Found, bool ReferenceInUse, string? ApprovalError);
}
