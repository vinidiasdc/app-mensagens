namespace Chat.API.Dominio.Dtos.Requisicoes;

public record class ListeMensagensRequisicao(Guid UsuarioId, Guid ConversaId, DateTimeOffset? Antes, int Limite) : IRequisicao;
