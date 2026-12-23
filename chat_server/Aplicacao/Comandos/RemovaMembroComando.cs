using Chat.API.Dominio.Dtos.Requisicoes;
using Chat.API.Dominio.Entidades;
using Chat.API.Dominio.Enumeradores;
using Chat.API.Dominio.Excecoes;
using Chat.API.Dominio.Repositorios;
using Chat.API.Dominio.Servicos;
using FluentValidation;

namespace Chat.API.Aplicacao.Comandos;

public class RemovaMembroComando(
    IValidator<AlteraMembroRequisicao> validator,
    IRepositorioConversas repositorio,
    INotificadorChat notificador) : ComandoSemRetornoAbstrato<AlteraMembroRequisicao>(validator)
{
    protected override async Task Processe(AlteraMembroRequisicao requisicao)
    {
        Conversa conversa = await repositorio.Obtenha(requisicao.ConversaId)
            ?? throw new ExcecaoNaoEncontrado("Conversa não encontrada.");

        if (conversa.Tipo != TipoConversa.Grupo)
            throw new ExcecaoDeNegocio("Só é possível remover membros de grupos.");

        if (conversa.CriadoPor != requisicao.UsuarioId)
            throw new ExcecaoProibido("Somente o criador do grupo pode remover participantes.");

        if (requisicao.MembroId == conversa.CriadoPor)
            throw new ExcecaoDeNegocio("O criador não pode ser removido do grupo.");

        if (!await repositorio.RemovaMembro(conversa.Id, requisicao.MembroId))
            throw new ExcecaoNaoEncontrado("O usuário não é membro deste grupo.");

        IReadOnlyList<Guid> membros = await repositorio.ListeIdsMembros(conversa.Id);
        await notificador.NotifiqueConversaAtualizada(membros.Append(requisicao.MembroId), conversa.Id);
    }
}
