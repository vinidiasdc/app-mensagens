using Chat.API.Aplicacao.Comandos;
using Chat.API.Dominio.Dtos.Requisicoes;
using Microsoft.AspNetCore.Mvc;

namespace Chat.API.Apresentacao.Endpoints;

public static class AutenticacaoEndpoints
{
    public static void AdicioneEndpointsAutenticacao(this WebApplication app)
    {
        RouteGroupBuilder grupo = app.MapGroup("/autenticacao");

        grupo.MapPost("/cadastro", async (CadastroUsuarioRequisicao requisicao, [FromServices] CadastroUsuarioComando comando) =>
            Results.Ok(await comando.Execute(requisicao)));

        grupo.MapPost("/login", async (LoginRequisicao requisicao, [FromServices] LoginComando comando) =>
            Results.Ok(await comando.Execute(requisicao)));

        grupo.MapPost("/google", async (LoginGoogleRequisicao requisicao, [FromServices] LoginGoogleComando comando) =>
            Results.Ok(await comando.Execute(requisicao)));
    }
}
