using Chat.API.Dominio.Dtos.Respostas;

namespace Chat.API.Dominio.Servicos;

public interface INotificadorChat
{
    Task NotifiqueMensagem(IEnumerable<Guid> usuarios, MensagemResposta mensagem);

    Task NotifiqueConversaAtualizada(IEnumerable<Guid> usuarios, Guid conversaId);
}
