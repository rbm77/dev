namespace Buslogix.Common.Auth
{
    public static class ServiceApiKeys
    {
        private static readonly string[] _serviceNames =
        [
            "SmsIngestionService",
            "EmailRetrievalService",
            "PaymentMatchingService",
            "PaymentAutoApprovalService",
            "PaymentPeriodSchedulingService",
            "MessageExtractionRetryService",
            "MessageExtractionPurgeService"
        ];

        // Returns the configuration problems found, without the key values. Empty when the keys are valid.
        public static List<string> Validate(IConfiguration configuration)
        {
            IConfigurationSection section = configuration.GetSection("ServiceApiKeys");
            List<string> errors = [];

            string[] missing = [.. _serviceNames.Where(name => string.IsNullOrWhiteSpace(section[name]))];
            if (missing.Length > 0)
            {
                errors.Add($"Services without a key: {string.Join(", ", missing)}.");
            }

            IEnumerable<IGrouping<string?, IConfigurationSection>> repeated = section.GetChildren()
                .Where(entry => !string.IsNullOrWhiteSpace(entry.Value))
                .GroupBy(entry => entry.Value)
                .Where(group => group.Count() > 1);
            foreach (IGrouping<string?, IConfigurationSection> group in repeated)
            {
                errors.Add($"Services with the same key: {string.Join(", ", group.Select(entry => entry.Key))}.");
            }

            return errors;
        }
    }
}
