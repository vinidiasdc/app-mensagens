using Chat.API.Dominio.Dtos.Requisicoes;
using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Repositorios;
using FluentValidation;

namespace Chat.API.Aplicacao.Consultas;

public class ConsultaConversas(
    IValidator<ListeConversasRequisicao> validator,
    IRepositorioConversas repositorio) : ConsultaAbstrato<ListeConversasRequisicao, IReadOnlyList<ConversaResposta>>(validator)
{
    protected override async Task<IReadOnlyList<ConversaResposta>?> Processe(ListeConversasRequisicao requisicao)
    {
        return await repositorio.ListeDoUsuario(requisicao.UsuarioId);
    }
}
