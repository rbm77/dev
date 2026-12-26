namespace Buslogix.Common.Shared
{
    public static class BusinessDate
    {
        private static readonly TimeZoneInfo _timeZone = TimeZoneInfo.FindSystemTimeZoneById("America/Costa_Rica");

        // Today in Costa Rica, independent of the server time zone (same rule as the frontend).
        public static DateTime Today => TimeZoneInfo.ConvertTimeFromUtc(DateTime.UtcNow, _timeZone).Date;
    }
}
