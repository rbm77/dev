using System.Text.Json;
using MySqlConnector;
using static Buslogix.Common.Shared.Enums;

namespace Buslogix.Common.Middlewares
{
    public class ExceptionMiddleware(RequestDelegate next, ILogHandler logHandler)
    {

        public async Task InvokeAsync(HttpContext context)
        {
            try
            {
                await next(context);
            }
            catch (MySqlException ex) when (HttpMethods.IsDelete(context.Request.Method) && ex.ErrorCode == MySqlErrorCode.RowIsReferenced2)
            {
                // Other records depend on the one being deleted, so the database rejected it. Nothing was deleted.
                await WriteResponse(context, StatusCodes.Status409Conflict, "The record has associated records.");
            }
            catch (Exception ex)
            {
                string log = ex.Message;
                if (ex.InnerException != null)
                {
                    log = string.Concat(log, " | ", ex.InnerException.Message);
                }
                await logHandler.WriteLog(log, LogType.Error);
                await WriteResponse(context, StatusCodes.Status500InternalServerError, "An unexpected error occurred.");
            }
        }

        private static Task WriteResponse(HttpContext context, int statusCode, string message)
        {
            context.Response.ContentType = "application/json";
            context.Response.StatusCode = statusCode;
            Error response = new() { Message = message };
            string jsonResponse = JsonSerializer.Serialize(response);
            return context.Response.WriteAsync(jsonResponse);
        }
    }
}
