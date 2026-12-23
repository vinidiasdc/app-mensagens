namespace Chat.API.Dominio.Dtos.Requisicoes;

public record class ObtenhaAnexoRequisicao(Guid UsuarioId, Guid ConversaId, Guid AnexoId) : IRequisicao;
