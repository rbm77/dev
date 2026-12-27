using System.Text;
using Microsoft.Extensions.Logging;
using Serilog.Context;
using static Buslogix.Common.Shared.Enums;

namespace Buslogix.Common.Logging
{
    public class LogHandler(ILogger<LogHandler> logger, IHttpContextAccessor httpContextAccessor) : ILogHandler
    {
        public Task WriteLog(string log, LogType logType, Exception? exception = null)
        {
            HttpContext? context = httpContextAccessor.HttpContext;

            string requestId = context?.Items["RequestId"] as string
                ?? LogScope.CurrentId
                ?? "-";

            int? companyId = context?.Items["CompanyId"] as int?
                ?? LogScope.CurrentCompanyId;

            string text = exception is null ? log : AppendDetail(log, exception);

            string companyText = companyId.HasValue ? companyId.Value.ToString() : "-";

            using (LogContext.PushProperty("RequestId", requestId))
            using (LogContext.PushProperty("CompanyId", companyText))
            {
                switch (logType)
                {
                    case LogType.Warning:
                        logger.LogWarning("{LogMessage}", text);
                        break;
                    case LogType.Error:
                        logger.LogError("{LogMessage}", text);
                        break;
                    default:
                        logger.LogInformation("{LogMessage}", text);
                        break;
                }
            }

            return Task.CompletedTask;
        }

        // Adds the exception types and stack traces below the message, without repeating any message or method.
        private static string AppendDetail(string log, Exception exception)
        {
            StringBuilder detail = new(log);
            HashSet<string> writtenMethods = [];

            for (Exception? current = exception; current != null; current = current.InnerException)
            {
                bool isMessageWritten = detail.ToString().Contains(current.Message);
                detail.AppendLine().Append(current.GetType().FullName);
                if (!isMessageWritten)
                {
                    detail.Append(": ").Append(current.Message);
                }

                foreach (string line in (current.StackTrace ?? string.Empty).Split(Environment.NewLine, StringSplitOptions.RemoveEmptyEntries))
                {
                    // The same method can appear again with another line number when an async call rethrows. The first one is where it failed.
                    string method = line.Split(" in ")[0];
                    if (!line.StartsWith("---") && writtenMethods.Add(method))
                    {
                        detail.AppendLine().Append(line);
                    }
                }
            }

            return detail.ToString();
        }
    }
}
