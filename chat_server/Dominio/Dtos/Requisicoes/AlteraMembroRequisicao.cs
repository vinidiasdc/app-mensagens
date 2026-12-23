namespace Chat.API.Dominio.Dtos.Requisicoes;

public record class AlteraMembroRequisicao(Guid UsuarioId, Guid ConversaId, Guid MembroId) : IRequisicao;
