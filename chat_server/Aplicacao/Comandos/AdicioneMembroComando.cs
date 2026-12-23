using Chat.API.Dominio.Dtos.Requisicoes;
using Chat.API.Dominio.Entidades;
using Chat.API.Dominio.Enumeradores;
using Chat.API.Dominio.Excecoes;
using Chat.API.Dominio.Repositorios;
using Chat.API.Dominio.Servicos;
using FluentValidation;

namespace Chat.API.Aplicacao.Comandos;

public class AdicioneMembroComando(
    IValidator<AlteraMembroRequisicao> validator,
    IRepositorioUsuarios repositorioUsuarios,
    IRepositorioConversas repositorioConversas,
    INotificadorChat notificador) : ComandoSemRetornoAbstrato<AlteraMembroRequisicao>(validator)
{
    protected override async Task Processe(AlteraMembroRequisicao requisicao)
    {
        Conversa conversa = await repositorioConversas.Obtenha(requisicao.ConversaId)
            ?? throw new ExcecaoNaoEncontrado("Conversa não encontrada.");

        if (conversa.Tipo != TipoConversa.Grupo)
            throw new ExcecaoDeNegocio("Só é possível adicionar membros em grupos.");

        if (conversa.CriadoPor != requisicao.UsuarioId)
            throw new ExcecaoProibido("Somente o criador do grupo pode adicionar participantes.");

        if (await repositorioUsuarios.ObtenhaPorId(requisicao.MembroId) is null)
            throw new ExcecaoNaoEncontrado("Usuário não encontrado.");

        await repositorioConversas.AdicioneMembro(conversa.Id, requisicao.MembroId);

        IReadOnlyList<Guid> membros = await repositorioConversas.ListeIdsMembros(conversa.Id);
        await notificador.NotifiqueConversaAtualizada(membros, conversa.Id);
    }
}
