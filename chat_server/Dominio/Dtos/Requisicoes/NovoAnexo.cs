using Chat.API.Dominio.Enumeradores;

namespace Chat.API.Dominio.Dtos.Requisicoes;

public record class NovoAnexo(
    Guid ConversaId,
    Guid RemetenteId,
    TipoMensagem Tipo,
    string? Legenda,
    string NomeArquivo,
    string TipoArquivo,
    long TamanhoBytes,
    string Chave);
