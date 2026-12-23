using Chat.API.Dominio.Dtos.Requisicoes;
using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Excecoes;
using Chat.API.Dominio.Repositorios;
using FluentValidation;

namespace Chat.API.Aplicacao.Consultas;

public class ConsultaMembros(
    IValidator<ListeMembrosRequisicao> validator,
    IRepositorioConversas repositorio) : ConsultaAbstrato<ListeMembrosRequisicao, IReadOnlyList<MembroResposta>>(validator)
{
    protected override async Task<IReadOnlyList<MembroResposta>?> Processe(ListeMembrosRequisicao requisicao)
    {
        if (!await repositorio.EhMembro(requisicao.ConversaId, requisicao.UsuarioId))
            throw new ExcecaoProibido("Você não participa desta conversa.");

        return await repositorio.ListeMembros(requisicao.ConversaId);
    }
}
