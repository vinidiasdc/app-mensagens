using Chat.API.Dominio.Dtos.Requisicoes;
using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Entidades;

namespace Chat.API.Dominio.Repositorios;

public interface IRepositorioMensagens : IRepositorio
{
    Task<MensagemResposta> Crie(Guid conversaId, Guid remetenteId, string conteudo);

    Task<MensagemResposta> CrieComAnexo(NovoAnexo anexo);

    Task<IReadOnlyList<MensagemResposta>> Liste(Guid conversaId, DateTimeOffset? antes, int limite);

    Task<Anexo?> ObtenhaAnexo(Guid conversaId, Guid anexoId);
}
