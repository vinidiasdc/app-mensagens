namespace Chat.API.Dominio.Dtos.Requisicoes;

public record class ListeMembrosRequisicao(Guid UsuarioId, Guid ConversaId) : IRequisicao;
