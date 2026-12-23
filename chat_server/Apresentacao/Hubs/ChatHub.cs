using Chat.API.Aplicacao.Comandos;
using Chat.API.Apresentacao.Extensoes;
using Chat.API.Dominio.Dtos.Requisicoes;
using Chat.API.Dominio.Excecoes;
using FluentValidation;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;

namespace Chat.API.Apresentacao.Hubs;

[Authorize]
public class ChatHub(ILogger<ChatHub> logger, EnviaMensagemComando enviaMensagem) : Hub
{
    public async Task EnviarMensagem(EnviarMensagemCorpo corpo)
    {
        try
        {
            await enviaMensagem.Execute(new EnviaMensagemRequisicao(
                Context.User!.ObtenhaUsuarioId(), corpo.ConversaId, corpo.Texto));
        }
        catch (ValidationException ex)
        {
            throw new HubException(string.Join(" ", ex.Errors.Select(e => e.ErrorMessage)));
        }
        catch (ExcecaoAplicacao ex)
        {
            throw new HubException(ex.Message);
        }
    }

    public override async Task OnConnectedAsync()
    {
        await base.OnConnectedAsync();

        logger.LogInformation("Usuário conectado: {NomeUsuario} | ID: {UsuarioId} | Conexão: {ConexaoId}",
            Context.User?.Identity?.Name, Context.UserIdentifier, Context.ConnectionId);
    }

    public override async Task OnDisconnectedAsync(Exception? exception)
    {
        logger.LogInformation(exception,
            "Usuário desconectado: {NomeUsuario} | ID: {UsuarioId} | Conexão: {ConexaoId}",
            Context.User?.Identity?.Name, Context.UserIdentifier, Context.ConnectionId);

        await base.OnDisconnectedAsync(exception);
    }
}
