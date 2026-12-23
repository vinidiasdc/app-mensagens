using Chat.API.Dominio.Dtos.Requisicoes;
using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Repositorios;
using FluentValidation;

namespace Chat.API.Aplicacao.Consultas;

public class ConsultaUsuarios(
    IValidator<BuscaUsuariosRequisicao> validator,
    IRepositorioUsuarios repositorio) : ConsultaAbstrato<BuscaUsuariosRequisicao, IReadOnlyList<UsuarioResposta>>(validator)
{
    protected override async Task<IReadOnlyList<UsuarioResposta>?> Processe(BuscaUsuariosRequisicao requisicao)
    {
        return await repositorio.Busque(requisicao.Termo.Trim(), requisicao.UsuarioId, requisicao.Limite);
    }
}
