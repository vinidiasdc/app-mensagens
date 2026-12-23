namespace Chat.API.Dominio.Dtos.Requisicoes;

public record class CrieGrupoRequisicao(Guid UsuarioId, string Nome, IReadOnlyList<Guid> Participantes) : IRequisicao;
