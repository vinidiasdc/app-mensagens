using Chat.API.Dominio.Dtos.Requisicoes;
using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Excecoes;
using Chat.API.Dominio.Repositorios;
using Chat.API.Dominio.Servicos;
using FluentValidation;

namespace Chat.API.Aplicacao.Comandos;

public class AbraConversaPrivadaComando(
    IValidator<AbraConversaPrivadaRequisicao> validator,
    IRepositorioUsuarios repositorioUsuarios,
    IRepositorioConversas repositorioConversas,
    INotificadorChat notificador) : ComandoComRetornoAbstrato<AbraConversaPrivadaRequisicao, ConversaResposta>(validator)
{
    protected override async Task<ConversaResposta> Processe(AbraConversaPrivadaRequisicao requisicao)
    {
        if (await repositorioUsuarios.ObtenhaPorId(requisicao.DestinatarioId) is null)
            throw new ExcecaoNaoEncontrado("Usuário não encontrado.");

        Guid conversaId = await repositorioConversas.ObtenhaOuCriePrivada(requisicao.UsuarioId, requisicao.DestinatarioId);

        await notificador.NotifiqueConversaAtualizada([requisicao.UsuarioId, requisicao.DestinatarioId], conversaId);

        return await repositorioConversas.ObtenhaResumo(conversaId, requisicao.UsuarioId)
            ?? throw new ExcecaoNaoEncontrado("Conversa não encontrada.");
    }
}
