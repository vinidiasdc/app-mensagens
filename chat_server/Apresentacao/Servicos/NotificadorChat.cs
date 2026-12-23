using Chat.API.Apresentacao.Hubs;
using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Servicos;
using Microsoft.AspNetCore.SignalR;

namespace Chat.API.Apresentacao.Servicos;

public class NotificadorChat(IHubContext<ChatHub> hub) : INotificadorChat
{
    public Task NotifiqueMensagem(IEnumerable<Guid> usuarios, MensagemResposta mensagem)
    {
        return hub.Clients.Users(ParaIds(usuarios)).SendAsync(EventosChat.ReceberMensagem, mensagem);
    }

    public Task NotifiqueConversaAtualizada(IEnumerable<Guid> usuarios, Guid conversaId)
    {
        return hub.Clients.Users(ParaIds(usuarios)).SendAsync(EventosChat.ConversaAtualizada, conversaId);
    }

    private static List<string> ParaIds(IEnumerable<Guid> usuarios) =>
        usuarios.Distinct().Select(id => id.ToString()).ToList();
}
