namespace Buslogix.Features.WhatsAppBot.Configuration
{
    public class WhatsAppOptions
    {
        public string VerifyToken { get; set; } = string.Empty;

        public string AppSecret { get; set; } = string.Empty;

        public string ApiVersion { get; set; } = "v21.0";

        public List<string> GetMissingKeyWarnings()
        {
            List<string> warnings = [];

            if (string.IsNullOrWhiteSpace(VerifyToken))
            {
                warnings.Add("'WhatsApp:VerifyToken' is not set: Meta cannot verify the webhook (403).");
            }

            if (string.IsNullOrWhiteSpace(AppSecret))
            {
                warnings.Add("'WhatsApp:AppSecret' is not set: every incoming WhatsApp message is rejected (401).");
            }

            return warnings;
        }
    }
}
