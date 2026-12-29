namespace Buslogix.Features.SystemConfigurations
{
    /// <summary>The system configuration has no API address, so a phone would not know where to connect. Nothing was saved.</summary>
    public class ApiUrlNotConfiguredException()
        : Exception("Falta configurar la dirección del API.");
}
