namespace Chat.API.Dominio.Dtos.Requisicoes;

public record class EnviaMensagemRequisicao(Guid UsuarioId, Guid ConversaId, string Texto) : IRequisicao;
