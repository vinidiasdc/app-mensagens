using Chat.API.Dominio.Dtos.Requisicoes;
using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Excecoes;
using Chat.API.Dominio.Repositorios;
using FluentValidation;

namespace Chat.API.Aplicacao.Consultas;

public class ConsultaMensagens(
    IValidator<ListeMensagensRequisicao> validator,
    IRepositorioConversas repositorioConversas,
    IRepositorioMensagens repositorioMensagens) : ConsultaAbstrato<ListeMensagensRequisicao, IReadOnlyList<MensagemResposta>>(validator)
{
    protected override async Task<IReadOnlyList<MensagemResposta>?> Processe(ListeMensagensRequisicao requisicao)
    {
        if (!await repositorioConversas.EhMembro(requisicao.ConversaId, requisicao.UsuarioId))
            throw new ExcecaoProibido("Você não participa desta conversa.");

        return await repositorioMensagens.Liste(requisicao.ConversaId, requisicao.Antes, requisicao.Limite);
    }
}
