namespace Chat.API.Dominio.Dtos.Requisicoes;

public record class ListeConversasRequisicao(Guid UsuarioId) : IRequisicao;
