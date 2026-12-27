using Buslogix.Features.EmailIngestion.Abstractions;
using MailKit;
using MailKit.Net.Imap;
using MailKit.Search;
using MailKit.Security;
using MimeKit;
using static Buslogix.Common.Shared.Enums;

namespace Buslogix.Features.EmailIngestion.Imap
{
    public class MailKitEmailClient(IEmailBodyTextExtractor bodyTextExtractor, ILogHandler logHandler) : IEmailClient
    {
        private const string ProcessedLabel = "Buslogix/Processed";

        public async Task<int> ProcessNewMessages(
            EmailAccount account,
            IReadOnlyList<string> senderAddresses,
            Func<string, Task<bool>> handleMessageText,
            CancellationToken ct = default)
        {
            if (senderAddresses.Count == 0)
            {
                return 0;
            }

            if (string.IsNullOrWhiteSpace(account.ImapHost) || string.IsNullOrWhiteSpace(account.EmailAddress) || string.IsNullOrWhiteSpace(account.AppPassword))
            {
                throw new InvalidOperationException($"Email account {account.CompanyId}/{account.Id} is missing host, address, or password.");
            }

            using ImapClient client = new();
            await client.ConnectAsync(account.ImapHost, account.ImapPort, SecureSocketOptions.SslOnConnect, ct);
            await client.AuthenticateAsync(account.EmailAddress, account.AppPassword, ct);

            IMailFolder inbox = client.Inbox;
            await inbox.OpenAsync(FolderAccess.ReadWrite, ct);

            string senderClause = string.Join(" OR ", senderAddresses.Select(address => $"from:{address}"));
            DateTime windowStart = account.LastCheckedAt?.AddHours(-1) ?? DateTime.UtcNow.Date;
            string rawQuery = $"({senderClause}) -label:\"{ProcessedLabel}\" after:{windowStart:yyyy/MM/dd}";

            IList<UniqueId> uids = await inbox.SearchAsync(SearchQuery.GMailRawSearch(rawQuery), ct);

            foreach (UniqueId uid in uids)
            {
                try
                {
                    MimeMessage message = await inbox.GetMessageAsync(uid, ct);
                    string text = bodyTextExtractor.ExtractPlainText(message);

                    bool markAsProcessed = await handleMessageText(text);
                    if (markAsProcessed)
                    {
                        await inbox.AddLabelsAsync(uid, [ProcessedLabel], silent: true, ct);
                    }
                }
                catch (Exception ex) when (ex is not OperationCanceledException)
                {
                    await logHandler.WriteLog(
                        $"Email ingestion: error processing message {uid} for account {account.EmailAddress} (company {account.CompanyId}): {ex.Message}",
                        LogType.Error, ex);
                }
            }

            await client.DisconnectAsync(true, ct);
            return uids.Count;
        }
    }
}
