using System.Text.Json.Serialization;

namespace Buslogix.Features.SmsDevices
{
    public class SmsDeviceSummary
    {
        public int Id { get; set; }
        public string? Description { get; set; }
        public bool IsLinked { get; set; }
        public bool IsEnabled { get; set; }
        [JsonConverter(typeof(DateTimeJsonConverter))]
        public DateTime? LastSmsAt { get; set; }

        public SmsDeviceSummary() { }
    }
}
