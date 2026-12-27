using System.ComponentModel.DataAnnotations;

namespace Buslogix.Common.Shared
{
    /// <summary>DECIMAL(10,2) amount greater than zero, the same rule the frontend applies.</summary>
    [AttributeUsage(AttributeTargets.Property)]
    public sealed class MoneyAttribute : ValidationAttribute
    {
        public const string InvalidAmountMessage = "The amount must be greater than 0, up to 99999999.99, with at most 2 decimals.";
        private const decimal MaxAmount = 99_999_999.99m;

        public MoneyAttribute() : base(InvalidAmountMessage) { }

        public override bool IsValid(object? value) => value is decimal amount && IsValidAmount(amount);

        public static bool IsValidAmount(decimal amount) => amount is > 0 and <= MaxAmount && decimal.Round(amount, 2) == amount;
    }
}
