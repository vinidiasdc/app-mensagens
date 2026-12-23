using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Entidades;

namespace Chat.API.Dominio.Repositorios;

public interface IRepositorioConversas : IRepositorio
{
    Task<Guid> ObtenhaOuCriePrivada(Guid usuarioId, Guid destinatarioId);

    Task<Guid> CrieGrupo(Guid criadorId, string nome, IReadOnlyCollection<Guid> participantes);

    Task<Conversa?> Obtenha(Guid conversaId);

    Task<IReadOnlyList<ConversaResposta>> ListeDoUsuario(Guid usuarioId);

    Task<ConversaResposta?> ObtenhaResumo(Guid conversaId, Guid usuarioId);

    Task<bool> EhMembro(Guid conversaId, Guid usuarioId);

    Task<IReadOnlyList<Guid>> ListeIdsMembros(Guid conversaId);

    Task<IReadOnlyList<MembroResposta>> ListeMembros(Guid conversaId);

    Task AdicioneMembro(Guid conversaId, Guid usuarioId);

    Task<bool> RemovaMembro(Guid conversaId, Guid usuarioId);
}
