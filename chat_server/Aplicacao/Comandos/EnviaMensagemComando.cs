using Chat.API.Dominio.Dtos.Requisicoes;
using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Excecoes;
using Chat.API.Dominio.Repositorios;
using Chat.API.Dominio.Servicos;
using FluentValidation;

namespace Chat.API.Aplicacao.Comandos;

public class EnviaMensagemComando(
    IValidator<EnviaMensagemRequisicao> validator,
    IRepositorioConversas repositorioConversas,
    IRepositorioMensagens repositorioMensagens,
    INotificadorChat notificador) : ComandoComRetornoAbstrato<EnviaMensagemRequisicao, MensagemResposta>(validator)
{
    protected override async Task<MensagemResposta> Processe(EnviaMensagemRequisicao requisicao)
    {
        if (!await repositorioConversas.EhMembro(requisicao.ConversaId, requisicao.UsuarioId))
            throw new ExcecaoProibido("Você não participa desta conversa.");

        MensagemResposta mensagem = await repositorioMensagens.Crie(
            requisicao.ConversaId, requisicao.UsuarioId, requisicao.Texto.Trim());

        IReadOnlyList<Guid> destinatarios = await repositorioConversas.ListeIdsMembros(requisicao.ConversaId);
        await notificador.NotifiqueMensagem(destinatarios, mensagem);

        return mensagem;
    }
}
