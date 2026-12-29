using System.Data;

namespace Buslogix.Features.SystemConfigurations
{
    public class SystemConfigurationRepository(IDataAccess dataAccess) : ISystemConfigurationRepository
    {
        public async Task<SystemConfiguration?> GetSystemConfiguration()
        {
            List<SystemConfiguration> rows = await dataAccess.ExecuteReader("get_system_configuration", CommandType.StoredProcedure,
                static reader => new SystemConfiguration
                {
                    ApiUrl = reader.GetStringOrDefault(0)
                }, null);

            return rows.FirstOrDefault();
        }
    }
}
