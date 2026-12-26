using System.Text.Json;
using System.Text.Json.Serialization;

namespace Buslogix.Common.Llm
{
    // An invalid date in the LLM response (e.g. 2026-02-31) is read as null instead of discarding the whole message.
    public class LenientDateJsonConverter : JsonConverter<DateTime?>
    {
        public override DateTime? Read(ref Utf8JsonReader reader, Type typeToConvert, JsonSerializerOptions options)
        {
            if (reader.TokenType == JsonTokenType.String)
            {
                return reader.TryGetDateTime(out DateTime date) ? date : null;
            }

            reader.Skip();
            return null;
        }

        public override void Write(Utf8JsonWriter writer, DateTime? value, JsonSerializerOptions options)
        {
            if (value.HasValue)
            {
                writer.WriteStringValue(value.Value);
            }
            else
            {
                writer.WriteNullValue();
            }
        }
    }
}
