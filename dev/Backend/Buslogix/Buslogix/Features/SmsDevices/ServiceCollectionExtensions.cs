namespace Buslogix.Features.SmsDevices
{
    public static class ServiceCollectionExtensions
    {
        public static IServiceCollection AddSmsDevices(this IServiceCollection services)
        {
            services.AddScoped<ISmsDeviceRepository, SmsDeviceRepository>();
            services.AddScoped<ISmsDeviceService, SmsDeviceService>();

            return services;
        }
    }
}
