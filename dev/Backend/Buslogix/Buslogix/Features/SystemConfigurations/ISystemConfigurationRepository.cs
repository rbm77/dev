
namespace Buslogix.Features.SystemConfigurations
{
    public interface ISystemConfigurationRepository
    {
        Task<SystemConfiguration?> GetSystemConfiguration();
    }
}
