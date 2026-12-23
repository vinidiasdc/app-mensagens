using Chat.API.Aplicacao.Comandos;
using Chat.API.Aplicacao.Consultas;
using Chat.API.Apresentacao.Extensoes;
using Chat.API.Dominio.Constantes;
using Chat.API.Dominio.Dtos.Requisicoes;
using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Excecoes;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace Chat.API.Apresentacao.Endpoints;

public static class ConversasEndpoints
{
    public record PrivadaCorpo(Guid DestinatarioId);

    public record GrupoCorpo(string Nome, List<Guid>? Participantes);

    public record MembroCorpo(Guid UsuarioId);

    public static void AdicioneEndpointsConversas(this WebApplication app)
    {
        RouteGroupBuilder grupo = app.MapGroup("/conversas").RequireAuthorization();

        grupo.MapGet("/", async (ClaimsPrincipal usuario, [FromServices] ConsultaConversas consulta) =>
            Results.Ok(await consulta.Execute(new ListeConversasRequisicao(usuario.ObtenhaUsuarioId()))));

        grupo.MapPost("/privadas", async (
            PrivadaCorpo corpo,
            ClaimsPrincipal usuario,
            [FromServices] AbraConversaPrivadaComando comando) =>
            Results.Ok(await comando.Execute(new AbraConversaPrivadaRequisicao(usuario.ObtenhaUsuarioId(), corpo.DestinatarioId))));

        grupo.MapPost("/grupos", async (
            GrupoCorpo corpo,
            ClaimsPrincipal usuario,
            [FromServices] CrieGrupoComando comando) =>
            Results.Ok(await comando.Execute(new CrieGrupoRequisicao(usuario.ObtenhaUsuarioId(), corpo.Nome, corpo.Participantes ?? []))));

        grupo.MapGet("/{conversaId:guid}/mensagens", async (
            Guid conversaId,
            ClaimsPrincipal usuario,
            [FromServices] ConsultaMensagens consulta,
            DateTimeOffset? antes,
            int? limite) =>
            Results.Ok(await consulta.Execute(new ListeMensagensRequisicao(usuario.ObtenhaUsuarioId(), conversaId, antes, limite ?? 50))));

        grupo.MapPost("/{conversaId:guid}/anexos", async (
            Guid conversaId,
            HttpRequest requisicao,
            ClaimsPrincipal usuario,
            [FromServices] EnvieAnexoComando comando) =>
        {
            if (requisicao.ContentLength > LimitesAnexo.MaximoBytesRequisicao)
                throw new ExcecaoTamanhoExcedido(
                    $"O arquivo deve ter no máximo {LimitesAnexo.MaximoBytesArquivo / 1024 / 1024} MB.");

            if (!requisicao.HasFormContentType)
                throw new ExcecaoDeNegocio("Envie o arquivo como multipart/form-data.");

            IFormCollection formulario = await requisicao.ReadFormAsync();
            IFormFile arquivo = formulario.Files.GetFile("arquivo")
                ?? throw new ExcecaoDeNegocio("Selecione um arquivo para enviar.");
            string? legenda = formulario["legenda"].FirstOrDefault();

            await using Stream conteudo = arquivo.OpenReadStream();

            return Results.Ok(await comando.Execute(new EnvieAnexoRequisicao(
                usuario.ObtenhaUsuarioId(),
                conversaId,
                arquivo.FileName,
                arquivo.ContentType,
                arquivo.Length,
                conteudo,
                legenda)));
        });

        grupo.MapGet("/{conversaId:guid}/anexos/{anexoId:guid}", async (
            Guid conversaId,
            Guid anexoId,
            ClaimsPrincipal usuario,
            HttpContext contexto,
            [FromServices] ConsultaAnexo consulta) =>
        {
            ArquivoAnexoResposta arquivo = (await consulta.Execute(
                new ObtenhaAnexoRequisicao(usuario.ObtenhaUsuarioId(), conversaId, anexoId)))!;

            contexto.Response.Headers.XContentTypeOptions = "nosniff";
            contexto.Response.Headers.CacheControl = "private, max-age=604800";

            return arquivo.EhImagem
                ? Results.File(arquivo.Conteudo, arquivo.TipoArquivo, enableRangeProcessing: true)
                : Results.File(arquivo.Conteudo, "application/octet-stream", arquivo.NomeArquivo, enableRangeProcessing: true);
        });

        grupo.MapGet("/{conversaId:guid}/membros", async (
            Guid conversaId,
            ClaimsPrincipal usuario,
            [FromServices] ConsultaMembros consulta) =>
            Results.Ok(await consulta.Execute(new ListeMembrosRequisicao(usuario.ObtenhaUsuarioId(), conversaId))));

        grupo.MapPost("/{conversaId:guid}/membros", async (
            Guid conversaId,
            MembroCorpo corpo,
            ClaimsPrincipal usuario,
            [FromServices] AdicioneMembroComando comando) =>
        {
            await comando.Execute(new AlteraMembroRequisicao(usuario.ObtenhaUsuarioId(), conversaId, corpo.UsuarioId));
            return Results.NoContent();
        });

        grupo.MapDelete("/{conversaId:guid}/membros/{membroId:guid}", async (
            Guid conversaId,
            Guid membroId,
            ClaimsPrincipal usuario,
            [FromServices] RemovaMembroComando comando) =>
        {
            await comando.Execute(new AlteraMembroRequisicao(usuario.ObtenhaUsuarioId(), conversaId, membroId));
            return Results.NoContent();
        });
    }
}
