namespace Buslogix.Common.Shared
{
    public static class Enums
    {
        public enum MaintenanceType
        {
            Preventive = 1,
            Corrective = 2,
            TechnicalInspection = 3
        }

        public enum IncidentType
        {
            Accident = 1,
            Breakdown = 2,
            Delay = 3,
            TrafficViolation = 4,
            SecurityEvent = 5
        }

        public enum PersonSearchField
        {
            Name = 1,
            LastName = 2,
            IdentityDocument = 3
        }

        public enum VehicleSearchField
        {
            LicensePlate = 1,
            Make = 2,
            Model = 3
        }

        public enum LogType
        {
            Info = 1,
            Error = 2,
            Warning = 3
        }

        public enum IngestionSource
        {
            Email = 1,
            Sms = 2,
            Retry = 3
        }

        public enum WhatsAppMessageType
        {
            Text = 1,
            Image = 2,
            Interactive = 3
        }
    }
}
