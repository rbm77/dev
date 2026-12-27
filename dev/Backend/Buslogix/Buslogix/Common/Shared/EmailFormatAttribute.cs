using System.ComponentModel.DataAnnotations;

namespace Buslogix.Common.Shared
{
    /// <summary>Email address format, the same pattern the frontend applies (zod).</summary>
    [AttributeUsage(AttributeTargets.Property)]
    public sealed class EmailFormatAttribute() : RegularExpressionAttribute(Format)
    {
        private const string Format = @"(?:[A-Za-z0-9_'+\-]+\.)*[A-Za-z0-9_'+\-]*[A-Za-z0-9_+-]@(?:[A-Za-z0-9][A-Za-z0-9\-]*\.)+[A-Za-z]{2,}";
    }
}
