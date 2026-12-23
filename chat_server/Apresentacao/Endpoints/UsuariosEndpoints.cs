using Chat.API.Aplicacao.Consultas;
using Chat.API.Apresentacao.Extensoes;
using Chat.API.Dominio.Dtos.Requisicoes;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace Chat.API.Apresentacao.Endpoints;

public static class UsuariosEndpoints
{
    public static void AdicioneEndpointsUsuarios(this WebApplication app)
    {
        RouteGroupBuilder grupo = app.MapGroup("/usuarios").RequireAuthorization();

        grupo.MapGet("/", async (
            ClaimsPrincipal usuario,
            [FromServices] ConsultaUsuarios consulta,
            string? busca,
            int? limite) =>
            Results.Ok(await consulta.Execute(
                new BuscaUsuariosRequisicao(usuario.ObtenhaUsuarioId(), busca ?? string.Empty, limite ?? 20))));
    }
}
