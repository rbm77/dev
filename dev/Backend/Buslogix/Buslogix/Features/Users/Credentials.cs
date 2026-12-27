namespace Buslogix.Features.Users
{
    public class Credentials
    {
        // Sizes of user.username and user.password.
        public const int UsernameMaxLength = 50;
        public const int PasswordMaxLength = 10;

        public string? Username { get; set; }
        public string? Password { get; set; }

        public Credentials() { }
    }
}
