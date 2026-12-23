using Chat.API.Dominio.Dtos.Requisicoes;
using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Excecoes;
using Chat.API.Dominio.Repositorios;
using Chat.API.Dominio.Servicos;
using FluentValidation;

namespace Chat.API.Aplicacao.Comandos;

public class CrieGrupoComando(
    IValidator<CrieGrupoRequisicao> validator,
    IRepositorioConversas repositorio,
    INotificadorChat notificador) : ComandoComRetornoAbstrato<CrieGrupoRequisicao, ConversaResposta>(validator)
{
    protected override async Task<ConversaResposta> Processe(CrieGrupoRequisicao requisicao)
    {
        List<Guid> participantes = requisicao.Participantes
            .Where(id => id != requisicao.UsuarioId)
            .Distinct()
            .ToList();

        if (participantes.Count == 0)
            throw new ExcecaoDeNegocio("O grupo precisa de pelo menos um participante além de você.");

        Guid conversaId = await repositorio.CrieGrupo(requisicao.UsuarioId, requisicao.Nome.Trim(), participantes);

        await notificador.NotifiqueConversaAtualizada(participantes.Append(requisicao.UsuarioId), conversaId);

        return await repositorio.ObtenhaResumo(conversaId, requisicao.UsuarioId)
            ?? throw new ExcecaoNaoEncontrado("Conversa não encontrada.");
    }
}
