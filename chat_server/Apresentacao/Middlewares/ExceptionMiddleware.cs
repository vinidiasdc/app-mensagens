using Chat.API.Dominio.Excecoes;
using FluentValidation;
using System.Net;
using System.Text.Json;

namespace Chat.API.Apresentacao.Middlewares;

public class ExceptionMiddleware(RequestDelegate next, ILogger<ExceptionMiddleware> logger)
{
    public async Task Invoke(HttpContext context)
    {
        try
        {
            await next(context);
        }
        catch (ValidationException ex)
        {
            await EscrevaResposta(context, (int)HttpStatusCode.BadRequest,
                ex.Errors.Select(e => e.ErrorMessage));
        }
        catch (ExcecaoAplicacao ex)
        {
            await EscrevaResposta(context, ex.StatusCode, [ex.Message]);
        }
        catch (BadHttpRequestException)
        {
            await EscrevaResposta(context, (int)HttpStatusCode.BadRequest, ["Requisição inválida."]);
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Erro não tratado");
            await EscrevaResposta(context, (int)HttpStatusCode.InternalServerError,
                ["Ocorreu um erro interno no servidor."]);
        }
    }

    private static async Task EscrevaResposta(HttpContext context, int status, IEnumerable<string> erros)
    {
        if (context.Response.HasStarted)
            return;

        context.Response.StatusCode = status;
        context.Response.ContentType = "application/json";

        await context.Response.WriteAsync(JsonSerializer.Serialize(new { erros }));
    }
}
