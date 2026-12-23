namespace Chat.API.Dominio.Dtos.Requisicoes;

public record class EnvieAnexoRequisicao(
    Guid UsuarioId,
    Guid ConversaId,
    string NomeArquivo,
    string? TipoArquivo,
    long TamanhoBytes,
    Stream Conteudo,
    string? Legenda) : IRequisicao;
