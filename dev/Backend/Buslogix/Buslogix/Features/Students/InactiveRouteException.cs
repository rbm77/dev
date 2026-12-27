namespace Buslogix.Features.Students
{
    /// <summary>The student cannot be assigned to an inactive route. Nothing was saved.</summary>
    public class InactiveRouteException() : Exception("The route is inactive.");
}
