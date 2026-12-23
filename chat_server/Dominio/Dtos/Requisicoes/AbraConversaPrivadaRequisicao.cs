namespace Chat.API.Dominio.Dtos.Requisicoes;

public record class AbraConversaPrivadaRequisicao(Guid UsuarioId, Guid DestinatarioId) : IRequisicao;
