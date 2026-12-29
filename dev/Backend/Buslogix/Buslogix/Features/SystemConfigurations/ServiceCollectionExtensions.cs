namespace Buslogix.Features.SystemConfigurations
{
    public static class ServiceCollectionExtensions
    {
        public static IServiceCollection AddSystemConfigurations(this IServiceCollection services)
        {
            services.AddScoped<ISystemConfigurationRepository, SystemConfigurationRepository>();

            return services;
        }
    }
}
