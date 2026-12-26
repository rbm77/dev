namespace Buslogix.Features.PaymentRequests
{
    /// <summary>The payment cannot be registered because another payment already has the receipt reference. The request went back to pending.</summary>
    public class ReceiptReferenceInUseException(Exception innerException)
        : Exception("The receipt reference is already registered in another payment.", innerException);
}
