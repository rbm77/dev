using System.ComponentModel.DataAnnotations;

namespace Buslogix.Common.Shared
{
    /// <summary>Percentage between 0.01 and 100 with at most 2 decimals, the same rule the frontend applies.</summary>
    [AttributeUsage(AttributeTargets.Property)]
    public sealed class PercentageAttribute() : ValidationAttribute("The percentage must be between 0.01 and 100, with at most 2 decimals.")
    {
        public override bool IsValid(object? value) =>
            value is decimal percentage && percentage is >= 0.01m and <= 100m && decimal.Round(percentage, 2) == percentage;
    }
}
